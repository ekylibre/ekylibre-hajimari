module Hajimari
  module Map
    class RegisteredGraphicParcelsController < ApplicationController
      respond_to :json

      def index
        cultivable_zones_shape = if (firstrun_geojson = read_geojson(:ekylibre_cultivable_zones_json) || {}).any?
                                   # Transform geometry collection to polygon or multipolygon
                                   Charta.new_geometry(Charta::GeoJSON.new(firstrun_geojson).geom.reduce(:+)).to_ewkt
                                 else
                                   Charta.empty_geometry
                                 end

        selected_ids = params[:selected_ids] ? params[:selected_ids].split(',') : []

        registered_graphic_parcels = RegisteredGraphicParcel.in_bounding_box(params[:bounding_box])
                                                            .select(:id, :shape, :city_name)
                                                            .without_intersected_with_selection(selected_ids)
                                                            .without_intersected_with_shape(cultivable_zones_shape)
                                                            .joins(<<~SQL).select(<<~SQL)
                                                              LEFT JOIN "registered_graphic_parcels" AS rgp2
                                                                ON (ST_INTERSECTS(registered_graphic_parcels.shape, rgp2.shape)
                                                                  AND NOT ST_TOUCHES(registered_graphic_parcels.shape, rgp2.shape))
                                                                  AND registered_graphic_parcels.id != rgp2.id
                                                            SQL
                                                              (ST_INTERSECTS(registered_graphic_parcels.shape, rgp2.shape)
                                                                AND NOT ST_TOUCHES(registered_graphic_parcels.shape, rgp2.shape)) AS intersected
                                                            SQL

        records = registered_graphic_parcels.collect do |r|
          [r[:shape], { id: r.id, intersected: r[:intersected], cityName: r[:city_name] }]
        end.transpose

        crop_zones = Charta.new_geometry "GEOMETRYCOLLECTION(#{Maybe(records.first).join(',').or_else { '' }})"
        respond_with crop_zones.to_json_feature_collection(records.last || [])
      end

      def find_import(nature = :ekylibre_backup, name = nil)
        name ||= nature
        Hajimari::Import.find_or_initialize(name.to_s.gsub(%r{[^\w/\.]+}, '_'), nature, name: name)
      end

      def read_geojson(nature)
        import = find_import(nature)
        import.read_geojson
      end
    end
  end
end
