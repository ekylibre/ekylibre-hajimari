# == License
# Ekylibre - Simple agricultural ERP
# Copyright (C) 2015 Brice Texier
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
module Hajimari
  class TelepacFilesController < StepController
    has_import :telepac_statement

    DEFAULT_YEAR = 2023

    before_action do
      @manifest = Manifest.load

      @telepac_upload = init_upload @manifest
    end

    def show
      redirect_to action: :edit
    end

    def edit
      @available_exchangers = available_exchangers
    end

    def update
      @telepac_upload.assign_attributes(permitted_params)

      if @telepac_upload.valid?
        Hajimari.write_telepac_import @telepac_upload.uploaded_data
        telepac_file = @telepac_upload.telepac_file

        additions = {
          company: {
            vegetal_activities: telepac_file.activities
          }
        }
        additions[:company][:name] = telepac_file.infos[:identity] if @manifest[:company][:name].blank?

        @manifest.deep_merge additions
        @manifest.add_import @telepac_upload.nature, Hajimari.imports_dir.join(Hajimari::TELEPAC_FILE_NAME)

        @manifest.write

        write_geojson(:ekylibre_cultivable_zones_json, telepac_file.islets_geojson.to_json)

        write_geojson(:ekylibre_land_parcels_json, telepac_file.land_parcels_geojson.to_json)
      end

      respond_to do |format|
        format.turbo_stream do
          render :update, locals: { pass: { telepac_upload: @telepac_upload, available_telepac_exchangers: available_exchangers } }
        end
      end
    end

    def destroy
      remove_cap_land_parcel_zones
      remove_cap_cultivable_zones
      remove_cap_activities @manifest
      destroy_telepac_file @manifest
      @manifest.write

      respond_to do |format|
        format.turbo_stream do
          render :update,
                 locals: { pass: { telepac_upload: init_upload(Manifest.load), available_telepac_exchangers: available_exchangers } }
        end
      end
    end

    private

      def remove_cap_cultivable_zones
        remaining_zones = (read_geojson(:ekylibre_cultivable_zones_json) || {}).fetch('features', []).reject { |f|
 f['properties']['nature'] == 'cap_land_parcel_cluster' }
        write_geojson(:ekylibre_cultivable_zones_json, { type: 'FeatureCollection', features: remaining_zones }.to_json)
      end

      def remove_cap_land_parcel_zones
        remaining_zones = (read_geojson(:ekylibre_land_parcels_json) || {}).fetch('features', []).reject { |f|
 f['properties']['nature'] == 'cap_land_parcel_cluster' }
        write_geojson(:ekylibre_land_parcels_json, { type: 'FeatureCollection', features: remaining_zones }.to_json)
      end

      def remove_cap_activities(manifest)
        manifest.remove_vegetal_activities @telepac_upload.telepac_file.activities
      end

      def available_exchangers
        ActiveExchanger::Base.exchangers
                             .values
                             .reject(&:deprecated)
                             .select { |e| e.vendor == :telepac }
                             .map(&:campaign)
                             .sort
      end

      def destroy_telepac_file(manifest)
        Hajimari.delete_telepac_file

        manifest.remove_import Hajimari::TELEPAC_FILE_NAME
      end

      def init_upload(manifest)
        attributes = { campaign: manifest.fetch(:telepac_campaign, DEFAULT_YEAR) }
        telepac = Hajimari.read_telepac_import
        begin
          attributes[:telepac_file] = TelepacFile.from_string telepac if telepac.present?
        rescue StandardError
          destroy_telepac_file manifest
        end

        TelepacUpload.new attributes
      end

      def permitted_params
        params.require('hajimari_telepac_upload')
              .permit(:campaign, :upload_file)
              .to_h.symbolize_keys
      end
  end
end
