# frozen_string_literal: true

module Hajimari
  module Map
    class RegisteredGraphicParcelsController < BaseController
      def index
        records = registered_records(RegisteredGraphicParcel, wizard_shapes(:ekylibre_cultivable_zones_json))

        features = records.map do |record, shape|
          intersected = records.any? { |other, other_shape| other.id != record.id && overlap?(shape, other_shape) }
          shape.to_json_feature(id: record.id, intersected: intersected, cityName: record.city_name)
        end

        render json: feature_collection(features)
      end
    end
  end
end
