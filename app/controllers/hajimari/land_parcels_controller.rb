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
  class LandParcelsController < Hajimari::StepController
    include HajimariHelper

    def destroy
      land_parcel = Hajimari::LandParcel.get(params[:id])
      Hajimari::LandParcel.update(params[:id], { activity_id: nil })
      if land_parcel&.activity&.land_parcels&.none?
        Hajimari::VegetalActivity.remove(land_parcel.activity_id)
      end
      vegetal_activities = Hajimari::VegetalActivity.all
      planned_surface_area = vegetal_activities.map(&:area).sum(Measure.new(0, :ha)).l(precision: 2)

      respond_to do |format|
        format.json {
          render json: {
            planned_surface_area: planned_surface_area,
            counter: hajimari_resources_counter(vegetal_activities, Hajimari::VegetalActivity, area: false),
            activity_area: land_parcel.activity&.area&.l(precision: 2)
          }
        }
      end
    end

    def split
      @land_parcel = Hajimari::LandParcel.get(params[:id])

      new_land_parcels = params.permit(plots: %i[name shape area])[:plots].to_h.values.map do |params|
        Hajimari::LandParcel.new({
                                   internal_id: SecureRandom.uuid,
                                   name: params['name'],
                                   nature: params['nature'],
                                   geojson_shape: JSON.parse(params['shape']).merge({ 'type' => 'Feature' }),
                                   area: params['area'],
                                   activity_id: @land_parcel.activity_id,
                                   cultivable_zone_id: @land_parcel.cultivable_zone_id,
                                 })
      end
      new_land_parcels.map do |land_parcel|
        Hajimari::LandParcel.add(land_parcel.as_json)
      end
      Hajimari::LandParcel.remove(params[:id])

      respond_to do |format|
        format.json { render(json: { newLandParcels: new_land_parcels.map(&:as_json), oldLandParcelId: params[:id] }, status: :created) }
      end
    end
  end
end
