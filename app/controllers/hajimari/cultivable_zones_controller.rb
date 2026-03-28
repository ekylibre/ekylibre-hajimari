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
  class CultivableZonesController < Hajimari::StepController
    include HajimariHelper

    def show
      manifest = Manifest.load
      manifest.fetch(:company, {})[:name] ||= request.host.split(/\./).first.humanize
      company = Hajimari::CompanyInformation.from_manifest(manifest, current_user)
      @company_centroid = company.centroid
      @firstrun_geojson = read_geojson(:ekylibre_cultivable_zones_json) || {}
      @cultivable_zones = Hajimari::CultivableZone.from_geojson_collection(@firstrun_geojson)
    end

    def new
      manifest = Manifest.load
      manifest.fetch(:company, {})[:name] ||= request.host.split(/\./).first.humanize
      company = Hajimari::CompanyInformation.from_manifest(manifest, current_user)
      @company_centroid = company.centroid
      welcome = Hajimari::Welcome.from_manifest(manifest, current_user)
      @country = welcome.country if welcome.country.present?
      create_import_files
      @firstrun_geojson = read_geojson(:ekylibre_cultivable_zones_json) || {}
      @cultivable_zones = Hajimari::CultivableZone.from_geojson_collection(@firstrun_geojson) || []
    end

    def destroy
      cultivable_zone = Hajimari::CultivableZone.get(params[:id])
      if Hajimari::CultivableZone.remove(params[:id])
        land_parcel_ids = Hajimari::LandParcel.all.select{ |land_parcel|
 land_parcel.cultivable_zone_id == cultivable_zone.internal_id }.map(&:internal_id)
        land_parcel_ids.each do |id|
          Hajimari::LandParcel.remove(id)
        end
        cultivable_zones = Hajimari::CultivableZone.all

        respond_to do |format|
          format.json { render json: {
              counter: hajimari_resources_counter(cultivable_zones, Hajimari::CultivableZone)
            }
          }
        end
      end
    end

    def create_many
      if permitted_params.keys.any?
        cultivable_zones = permitted_params.values.map do |param|
          Hajimari::CultivableZone.new(param.to_unsafe_h.symbolize_keys)
        end
        if (valid = cultivable_zones.map(&:valid?).all?)
          cultivable_zones.each do |cultivable_zone|
            Hajimari::CultivableZone.add(cultivable_zone.as_json)
            # if no land parcel have cultivable_zone_id = current cultivable zone - internal id
            # then create it from cultivable zone attributes
            if Hajimari::LandParcel.all.none?{ |land_parcel| land_parcel.cultivable_zone_id == cultivable_zone.internal_id }
              land_parcel = Hajimari::LandParcel.new(
                cultivable_zone.attributes.merge(
                  { cultivable_zone_id: cultivable_zone.internal_id }
                )
              )
              Hajimari::LandParcel.add(land_parcel.as_json)
            end
          end
        end
      end

      respond_to do |format|
        if valid
          format.js { render js: "window.location = '#{hajimari_cultivable_zones_path}'" }
        else
          format.json {
            render json: { errors: cultivable_zones.map(&:errors).map(&:full_messages).flatten.compact }, status: :unprocessable_entity
          }
        end
      end
    end

    private

      def permitted_params
        params.permit(cultivable_zones: %i[internal_id name nature geojson_shape area registered_crop_zone_id]).require(:cultivable_zones)
      end

      def create_import_files
        %i[ekylibre_cultivable_zones_json ekylibre_land_parcels_json].each do |import_name|
          import = Hajimari::Import.find_or_initialize(import_name.to_s, import_name, name: import_name)
          next if import.exist?

          import.create_file
        end
      end
  end
end
