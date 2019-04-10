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

    DEFAULT_YEAR = 2018

    def show
      redirect_to action: :edit
    end

    def edit
      @manifest = Manifest.load

      @france_with_dom_array = FRANCE_WITH_DOM

      @telepac_upload = init_upload @manifest
    end

    def update
      @manifest = Manifest.load

      @telepac_upload = init_upload @manifest
      @telepac_upload.attributes = permitted_params

      if @telepac_upload.valid?
        Hajimari.write_telepac_import @telepac_upload.uploaded_data
        telepac_file = @telepac_upload.telepac_file

        additions = {
          company: {
            activities: telepac_file.activities
          },
          preferences: { create_activities_from_telepac: true }
        }
        additions[:company][:name] = telepac_file.infos[:identity] if @manifest[:company][:name].blank?

        @manifest.deep_merge additions
        @manifest.add_import @telepac_upload.nature, Hajimari.imports_dir.join(Hajimari::TELEPAC_FILE_NAME)

        @manifest.write

        cultivable_zones = read_geojson(:ekylibre_cultivable_zones_json)
        unless cultivable_zones
          write_geojson(:ekylibre_cultivable_zones_json, telepac_file.islets_geojson.to_json)
        end
      end

      respond_to do |format|
        format.js do
          render :update, locals: { pass: { telepac_upload: @telepac_upload, available_telepac_exchangers: (2014..2018).to_a } }
        end
      end
    end

    def destroy
      @manifest = Manifest.load
      @telepac_upload = init_upload @manifest

      destroy_telepac_file @manifest

      @manifest.write

      respond_to do |format|
        format.js do
          render :update, locals: { pass: { telepac_upload: init_upload(Manifest.load), available_telepac_exchangers: (2014..2018).to_a } }
        end
      end

    end

    private

      def destroy_telepac_file(manifest)
        Hajimari.delete_telepac_file

        manifest.remove_import Hajimari.imports_dir.join(Hajimari::TELEPAC_FILE_NAME)
      end

      def init_upload(manifest)
        attributes = { campaign: manifest.fetch(:telepac_campaign, DEFAULT_YEAR) }
        telepac = Hajimari.read_telepac_import
        begin
          attributes[:telepac_file] = TelepacFile.from_string telepac if telepac
        rescue Exception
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