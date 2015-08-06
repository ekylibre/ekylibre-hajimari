require 'test_helper'

class Backend::Hajimari::CapImportsControllerTest < ActionController::TestCase

  def setup
    @cap_import_file = File.open(Rails.root.join('plugins','hajimari','test', 'fixtures', 'files', 'cap_import_file.xml'))
  end

  test 'should import cap file and return embedded shapes using geojson' do

    cap_import = CapImport.new({file: Hajimari.cap_import_file})
    cap_import.save @cap_import_file.read

    assert cap_import.exist?

    cap_headers = cap_import.headers.deep_symbolize_keys!

    assert_not_empty cap_headers

    assert_equal 'GAEC DUPONT', cap_headers[:demandeur][:identification_societe][:exploitation]


    assert cap_import.valid?

    cap_import.shapes(of: [:land_parcel_clusters], only: [:geometries])

    geometries = cap_import.as_wrapped_gml

    assert_not_empty geometries

    cap_geojson = ::Charta::Geometry.new(geometries, nil, 'gml').transform(:WGS84).to_geojson

    assert_not_empty cap_geojson


  end

  def teardown
    File.delete Hajimari.cap_import_file
  end

end
