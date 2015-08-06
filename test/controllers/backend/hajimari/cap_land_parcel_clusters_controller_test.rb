require 'test_helper'

class Backend::Hajimari::CapLandParcelClustersControllerTest < ActionController::TestCase

  def setup
    @geojson_import_file = File.open(Rails.root.join('plugins','hajimari','test', 'fixtures', 'files', 'geojson_import_file.json'))
    @gml_import_file = File.open(Rails.root.join('plugins','hajimari','test', 'fixtures', 'files', 'gml_import_file.xml'))
    @kml_import_file = File.open(Rails.root.join('plugins','hajimari','test', 'fixtures', 'files', 'kml_import_file.kml'))
  end

  test 'should import gml file and return shapes using geojson' do

    gml_import = GmlImport.new({file: Hajimari.gml_import_file})
    gml_import.save @gml_import_file.read

    assert gml_import.exist?

    assert gml_import.valid?

    gml_import.shapes

    geometries = gml_import.as_wrapped_gml

    assert_not_empty geometries

    gml_geojson = ::Charta::Geometry.new(geometries, nil, 'gml').transform(:WGS84).to_geojson

    assert_not_empty gml_geojson

  end

  test 'should import kml file and return shapes using geojson' do

    kml_import = KmlImport.new({file: Hajimari.kml_import_file})
    kml_import.save @kml_import_file.read

    assert kml_import.exist?

    assert kml_import.valid?

    kml_import.shapes

    geometries = kml_import.as_wrapped_kml

    assert_not_empty geometries

    kml_geojson = ::Charta::Geometry.new(geometries, nil, 'kml').transform(:WGS84).to_geojson

    assert_not_empty kml_geojson

  end

  test 'should import geojson file and return shapes using geojson' do

    geojson_import = GeojsonImport.new({file: Hajimari.geojson_import_file})
    geojson_import.save @geojson_import_file.read

    assert geojson_import.exist?

    assert geojson_import.valid?

    geometries = geojson_import.shapes({to: :json})

    assert_not_empty geometries

    geojson = ::Charta::Geometry.new(geometries, nil).transform(:WGS84).to_geojson

    assert_not_empty geojson

  end


  def teardown
    File.delete Hajimari.gml_import_file if File.exist? Hajimari.gml_import_file
    File.delete Hajimari.geojson_import_file if File.exist? Hajimari.geojson_import_file
    File.delete Hajimari.kml_import_file if File.exist? Hajimari.kml_import_file
  end

end
