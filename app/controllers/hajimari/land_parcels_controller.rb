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

      render json: {
        planned_surface_area: planned_surface_area,
        counter: hajimari_resources_counter(vegetal_activities, Hajimari::VegetalActivity, area: false),
        activity_area: land_parcel&.activity&.area&.l(precision: 2)
      }
    end

    # Polygons of the land parcel cut by a line (GeoJSON LineString in the
    # "line" parameter) computed by PostGIS, as a FeatureCollection with their
    # area (m²) and perimeter (m), shown on the map before the split
    def split_preview
      land_parcel = Hajimari::LandParcel.get(params[:id])
      return head :not_found unless land_parcel

      line = Geo.new_geometry(params.require(:line).to_s)
      sql = ActiveRecord::Base.send(:sanitize_sql_array, [<<~SQL, land_parcel.shape.to_ewkt, line.to_ewkt])
        SELECT ST_AsGeoJSON(geom) AS geometry, ST_Area(geom::geography) AS area, ST_Perimeter(geom::geography) AS perimeter
          FROM (SELECT (ST_Dump(ST_Split(ST_MakeValid(ST_GeomFromEWKT(?)), ST_GeomFromEWKT(?)))).geom AS geom) AS parts
         WHERE GeometryType(geom) = 'POLYGON'
      SQL
      features = ActiveRecord::Base.connection.select_all(sql).map.with_index(1) do |row, index|
        { type: 'Feature', properties: { num: index, area: row['area'].to_f, perimeter: row['perimeter'].to_f }, geometry: JSON.parse(row['geometry']) }
      end
      render json: { type: 'FeatureCollection', features: features }
    rescue ArgumentError, ActiveRecord::StatementInvalid, JSON::ParserError
      render json: { type: 'FeatureCollection', features: [] }, status: :unprocessable_entity
    end

    def split
      @land_parcel = Hajimari::LandParcel.get(params[:id])

      plots = params.permit(plots: %i[name shape area nature]).fetch(:plots, {}).to_h.values
      new_land_parcels = plots.map do |plot|
        Hajimari::LandParcel.new(**{
                                   internal_id: SecureRandom.uuid,
                                   name: plot['name'],
                                   nature: plot['nature'],
                                   geojson_shape: JSON.parse(plot['shape']).merge({ 'type' => 'Feature' }),
                                   area: plot['area'],
                                   activity_id: @land_parcel.activity_id,
                                   cultivable_zone_id: @land_parcel.cultivable_zone_id,
                                 })
      end
      new_land_parcels.map do |land_parcel|
        Hajimari::LandParcel.add(land_parcel.as_json)
      end
      Hajimari::LandParcel.remove(params[:id])

      render(json: { newLandParcels: new_land_parcels.map(&:as_json), oldLandParcelId: params[:id] }, status: :created)
    end
  end
end
