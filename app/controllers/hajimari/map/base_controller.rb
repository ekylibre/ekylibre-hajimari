# frozen_string_literal: true

module Hajimari
  module Map
    # Registered shapes (lexicon) shown on the maps of the wizard, except the
    # ones intersecting the shapes already added (selection or wizard files).
    # Filtered with RGeo so that the datasets read from the Lexicon API while
    # the local tables are empty (Ekylibre::Lexicon::Remote) work too.
    class BaseController < ApplicationController
      protected

        # @return [Array<Geo::Geometry>] shapes of the features of a wizard file
        def wizard_shapes(nature)
          json = Hajimari::Import.find_or_initialize(nature.to_s, nature, name: nature).read_geojson
          return [] unless json

          json.fetch('features', []).filter_map do |feature|
            Geo.from_geojson(feature)
          rescue StandardError
            nil
          end
        end

        # Bounding box parameter as "x_min,y_min,x_max,y_max" (numbers only)
        def bounding_box
          values = params[:bounding_box].to_s.scan(/-?\d+(?:\.\d+)?(?:e-?\d+)?/i).first(4)
          values.size == 4 ? values.map(&:to_f).join(',') : nil
        end

        def selected_ids
          params[:selected_ids].to_s.split(',').map(&:strip).compact_blank
        end

        # Interiors intersect (touching shapes are kept)
        def overlap?(shape, other)
          shape.feature.intersects?(other.feature) && !shape.feature.touches?(other.feature)
        rescue StandardError
          false
        end

        # @return [Array<Array(record, Geo::Geometry)>]
        def registered_records(model, excluded_shapes)
          return [] unless bounding_box

          selected = selected_ids.any? ? model.where(id: selected_ids).to_a : []
          excluded = excluded_shapes + selected.filter_map(&:shape)

          model.in_bounding_box(bounding_box).to_a.filter_map do |record|
            shape = record.shape
            next if shape.nil? || selected_ids.include?(record.id.to_s)
            next if excluded.any? { |other| overlap?(shape, other) }

            [record, shape]
          end
        end

        def feature_collection(features)
          { type: 'FeatureCollection', features: features }
        end
    end
  end
end
