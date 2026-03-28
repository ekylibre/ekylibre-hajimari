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
  class VegetalActivitiesController < Hajimari::StepController
    include HajimariHelper

    def show
      @firstrun_geojson = read_geojson(:ekylibre_cultivable_zones_json) || {}
      @cultivable_zones = Hajimari::CultivableZone.from_geojson_collection(@firstrun_geojson)
      manifest = load_manifest
      manifest[:company] ||= {}

      company = Hajimari::CompanyInformation.from_manifest(manifest, current_user)
      @company_centroid = company.centroid

      @activities = Hajimari::VegetalActivity.all
      @total_surface_area = @cultivable_zones.map(&:area).sum(Measure.new(0, :ha)).l(precision: 2)
      @planned_surface_area = @activities.map(&:area).sum(Measure.new(0, :ha)).l(precision: 2)
    end

    def new
      @firstrun_geojson = read_geojson(:ekylibre_land_parcels_json) || {}
      @activities = Hajimari::VegetalActivity.all
      @activity = Hajimari::VegetalActivity.new
    end

    def create
      uuid = SecureRandom.uuid
      @activity = Hajimari::VegetalActivity.new(vegetal_activity_permitted_params.merge(id: uuid ))

      if @activity.valid?
        Hajimari::VegetalActivity.add(@activity)
        land_parcels_permitted_params.values.map do |param|
          land_parcel = Hajimari::LandParcel.get(param[:internal_id])
          if land_parcel.present?
            Hajimari::LandParcel.update(param[:internal_id], activity_id: @activity.id )
          end
        end

        respond_to do |format|
          format.js { render js: "window.location = '#{hajimari_vegetal_activities_path}'" }
        end

      else
        respond_to do |format|
          format.js {  render js: "ekylibre.vegetalActivityForm.renderErrors(#{@activity.errors.full_messages})" }
        end
      end

    end

    private

      def vegetal_activity_permitted_params
        params.require(:hajimari_vegetal_activity)
              .permit(:family, :production_system_name, :production_reference_name, :production_cycle,
                      :production_started_on, :production_started_on_year, :production_stopped_on, :production_stopped_on_year)
      end

      def land_parcels_permitted_params
        params.require(:land_parcels).permit!
      end
  end
end
