require 'test_helper'

module Hajimari
  class BuildingTest < ActiveSupport::TestCase
    include FixtureFilesRestoration

    SQUARE = [[[0.0, 45.0], [0.001, 45.0], [0.001, 45.001], [0.0, 45.001], [0.0, 45.0]]].freeze

    setup do
      @djson = GeoJSON.feat({ 'internal_id' => 4242, 'removable' => false, 'name' => 'name_division' }, GeoJSON.poly(SQUARE))
      @json = GeoJSON.feat({ 'internal_id' => 42, 'removable' => false, 'name' => 'name', 'divisions' => GeoJSON.feat_collection(@djson) },
                           GeoJSON.poly(SQUARE))
    end

    test 'from_json should initialize tree' do
      assert ::Geo::GeoJSON.valid?(@json)
      building = Building.from_geojson @json
      validate_building building
    end

    test 'from_json should handle FeatureCollection as well' do
      json = GeoJSON.feat_collection @json
      assert ::Geo::GeoJSON.valid?(json)
      buildings = Building.from_geojson_collection json
      assert_equal 1, buildings.size
      buildings.each(&method(:validate_building))
    end

    test 'add_default_division' do
      json = @json.merge('properties' => @json['properties'].merge('divisions' => {}))
      building = Building.from_geojson json
      assert building.divisions.empty?
      building.add_default_division
      assert_equal 1, building.divisions.length
      assert building.valid?, building.errors.full_messages.to_sentence
    end

    test 'as_json' do
      building = Building.new(
        internal_id: 42,
        name: 'name',
        area: nil,
        registered_building_id: nil,
        geojson_shape: GeoJSON.poly(SQUARE),
        divisions: [BuildingDivision.new(name: 'div_name', geojson_shape: GeoJSON.poly(SQUARE))]
      )
      assert building.valid?, building.errors.full_messages.to_sentence
      json = JSON.parse building.to_json
      assert ::Geo::GeoJSON.valid?(json)
      assert_equal 'FeatureCollection', json['properties']['divisions']['type']
      assert_equal SQUARE, json['geometry']['coordinates']
    end

    def validate_building(building)
      assert building.valid?, building.errors.full_messages.to_sentence
      assert_equal 'name', building.name
      assert_equal 42, building.internal_id
      assert_equal false, building.removable
      assert_equal SQUARE, building.shape.to_json_object['coordinates']
      assert_equal 1, building.divisions.length
    end
  end
end
