module Hajimari
  module Map
    class RegisteredCadastralBuildingsController < ApplicationController
      respond_to :json

      def index
        buildings_shape = if (firstrun_geojson = read_geojson(:ekylibre_buildings_json) || {}).any?
                            # Transform geometry collection to polygon or multipolygon
                            Charta.new_geometry(Charta::GeoJSON.new(firstrun_geojson).geom.reduce(:+)).to_ewkt
                          else
                            Charta.empty_geometry
                          end

        selected_ids = params[:selected_ids] ? params[:selected_ids].split(',') : []

        registered_buildings = RegisteredCadastralBuilding.in_bounding_box(params[:bounding_box])
                                                            .without_intersected_with_selection(selected_ids)
                                                            .without_intersected_with_shape(buildings_shape)
                                                            .select(:nature, :shape, :id)

        records = registered_buildings.collect do |r|
          [r[:shape], { id: r.id, nature: r.nature }]
        end.transpose

        buildings = Charta.new_geometry "GEOMETRYCOLLECTION(#{Maybe(records.first).join(',').or_else { '' }})"
        respond_with buildings.to_json_feature_collection(records.last || [])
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
