module Hajimari
  class CultivableZoneTest < ActiveSupport::TestCase
    test '#activty return associated activity' do
      assert_equal Hajimari::VegetalActivity, Hajimari::LandParcel.all.first.activity.class
    end

    teardown do
      datasource_path = Hajimari::LandParcel.import.path
      FileUtils.cp(datasource_path.to_s+'.backup', datasource_path )
    end
  end
end
