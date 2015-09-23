require 'test_helper'

class Hajimari::TelepacFilesControllerTest < ActionController::TestCase
  def setup
    @telepac_file = File.open(Rails.root.join('plugins', 'hajimari', 'test', 'fixtures', 'files', 'telepac_file.xml'))
  end

  test 'should import cap file and return embedded shapes using geojson' do
    telepac_file = TelepacFile.find_or_initialize
    telepac_file.data = @telepac_file.read

    assert telepac_file.exist?

    infos = telepac_file.infos
    assert_not_empty infos
    assert_equal 'GAEC DUPONT', infos[:producteurs][:producteur][:demandeur][:identification_societe][:exploitation]

    assert telepac_file.valid?

    telepac_file.shapes(of: [:land_parcel_clusters], only: [:geometries])
    geometries = telepac_file.as_geojson
    assert_not_empty geometries
  end

  def teardown
    TelepacFile.destroy
  end
end
