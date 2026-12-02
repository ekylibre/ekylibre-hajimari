require 'test_helper'

module Hajimari
  class BuildingDivisionTest < ActiveSupport::TestCase
    SQUARE = [[[0.0, 45.0], [0.001, 45.0], [0.001, 45.001], [0.0, 45.001], [0.0, 45.0]]].freeze

    test 'from_geojson' do
      json = GeoJSON.feat({ 'name' => 'name', 'internal_id' => 42, 'level' => 13, 'removable' => false }, GeoJSON.poly(SQUARE))
      assert ::Geo::GeoJSON.valid?(json)
      division = BuildingDivision.from_geojson json

      assert_equal 'name', division.name
      assert_equal 42, division.internal_id
      assert_equal 13, division.level
      assert_equal false, division.removable
      assert division.valid?
    end

    test 'as_json' do
      division = BuildingDivision.new(name: 'name', geojson_shape: GeoJSON.poly(SQUARE))

      jstr = division.to_json
      json = JSON.parse jstr
      assert ::Geo::GeoJSON.valid?(json)
      assert_equal 'name', json['properties']['name']
      assert_equal SQUARE, json['geometry']['coordinates']
    end
  end
end
