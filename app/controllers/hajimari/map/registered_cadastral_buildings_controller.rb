# frozen_string_literal: true

module Hajimari
  module Map
    class RegisteredCadastralBuildingsController < BaseController
      def index
        records = registered_records(RegisteredCadastralBuilding, wizard_shapes(:ekylibre_buildings_json))

        features = records.map do |record, shape|
          shape.to_json_feature(id: record.id, nature: record.nature)
        end

        render json: feature_collection(features)
      end
    end
  end
end
