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
  class BuildingsController < Hajimari::StepController
    include HajimariHelper

    def show
      manifest = load_manifest_with_defaults
      manifest.fetch(:company, {})[:name] ||= request.host.split(/\./).first.humanize
      company = Hajimari::CompanyInformation.from_manifest(manifest, current_user)
      @company_centroid = company.centroid
      @firstrun_geojson = read_geojson(:ekylibre_buildings_json) || {}
      @buildings = Hajimari::Building.from_geojson_collection(@firstrun_geojson)
    end

    def new
      manifest = load_manifest_with_defaults
      manifest.fetch(:company, {})[:name] ||= request.host.split(/\./).first.humanize
      company = Hajimari::CompanyInformation.from_manifest(manifest, current_user)
      @company_centroid = company.centroid
      welcome = Hajimari::Welcome.from_manifest(manifest, current_user)
      @country = welcome.country if welcome.country.present?
      create_import_files
      @firstrun_geojson = read_geojson(:ekylibre_buildings_json) || {}
      @buildings = Hajimari::Building.from_geojson_collection(@firstrun_geojson)
    end

    def destroy
      if Hajimari::Building.remove(params[:id])
        buildings = Hajimari::Building.all

        respond_to do |format|
          format.json { render json: {
              counter: hajimari_resources_counter(buildings, Hajimari::Building)
            }
          }
        end
      end
    end

    def create_many
      if permitted_params.keys.any?
        buildings = permitted_params.values.map do |param|
          building = Hajimari::Building.new(param.to_unsafe_h.symbolize_keys)
          building.add_default_division
          building
        end
        if (valid = buildings.map(&:valid?).all?)
          buildings.each do |building|
            Hajimari::Building.add(building.as_json)
          end
        end
      end

      respond_to do |format|
        if valid
          format.js { render js: "window.location = '#{hajimari_buildings_path}'" }
        else
          format.json {
            render json: { errors: buildings.map(&:errors).map(&:full_messages).flatten.compact }, status: :unprocessable_entity
          }
        end
      end
    end

    private

      def permitted_params
        params.permit(buildings: %i[internal_id name geojson_shape area registered_building_id]).require(:buildings)
      end

      def create_import_files
        %i[ekylibre_buildings_json].each do |import_name|
          import = Hajimari::Import.find_or_initialize(import_name.to_s, import_name, name: import_name)
          next if import.exist?

          import.create_file
        end
      end
  end
end
