require 'test_helper'

module Hajimari
  class BuildingTest < ActionController::TestCase

    setup do
      @djson = GeoJSON.feat({ 'internal_id' => 4242, 'removable' => false, 'name' => 'name_division' }, GeoJSON.poly([[[42, 13]]]))
      @json = GeoJSON.feat({ 'internal_id' => 42, 'removable' => false, 'name' => 'name', 'divisions' => GeoJSON.feat_collection(@djson) },
                           GeoJSON.poly([[[42, 13]]]))
    end

    test 'from_json should initialize tree' do
      assert ::Charta::GeoJSON.valid?(@json)
      building = Building.from_geojson @json
      validate_building building
    end

    test 'from_json should handle FeatureCollection as well' do
      json = GeoJSON.feat_collection @json
      assert ::Charta::GeoJSON.valid?(json)
      building = Building.from_geojson_collection json
      building.each(&method(:validate_building))
    end

    test 'add_default_division' do
      json = @json.merge('properties' => @json['properties'].merge('divisions' => Hash.new))
      building = Building.from_geojson json
      assert building.divisions.empty?
      building.add_default_division
      assert_equal 1, building.divisions.length
      assert building.valid?
    end

    test 'as_json' do
      building = Building.new(
        name: 'name',
        geometry: [[[42, 13]]],
        divisions: [BuildingDivision.new(
          name: 'div_name',
          geometry: [[[43, 13]]]
        )]
      )
      assert building.valid?
      jstr = building.to_json
      assert ::Charta::GeoJSON.valid?(jstr)
      json = JSON.parse jstr
      assert_equal 'FeatureCollection', json['properties']['divisions']['type']
    end

    def validate_building(building)
      assert building.valid?
      assert_equal 'name', building.name
      assert_equal 42, building.internal_id
      assert_equal false, building.removable
      assert_equal [[[42, 13]]], building.geometry
      assert_equal 1, building.divisions.length
    end

  end
end
