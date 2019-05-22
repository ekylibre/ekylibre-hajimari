require 'test_helper'

module Hajimari
  class BuildingDivisionTest < ActionController::TestCase

    test 'from_geojson' do
      json = GeoJSON.feat({'name' => 'name', 'internal_id' => 42, 'level' => 13, 'removable' => false}, GeoJSON.poly([[[42, 0]]]))
      assert ::Charta::GeoJSON.valid?(json)
      division = BuildingDivision.from_geojson json

      assert_equal 'name', division.name
      assert_equal 42, division.internal_id
      assert_equal 13, division.level
      assert_equal false, division.removable
      assert division.valid?
    end

    test 'as_json' do
      division = BuildingDivision.new(
          name: 'name',
          geometry: [[[42, 13]]]
      )

      jstr = division.to_json
      assert ::Charta::GeoJSON.valid?(jstr)
      json = JSON.parse jstr
      assert_equal 'name', json['properties']['name']
      assert_equal [[[42, 13]]], json['geometry']['coordinates']
    end

  end
end