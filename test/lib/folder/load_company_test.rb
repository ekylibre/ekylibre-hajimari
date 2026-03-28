require 'test_helper'

module Ekylibre
  module Folder
    class LoadCompanyTest < Ekylibre::Testing::ApplicationTestCase::WithFixtures
      test 'load_company create vegetal_activities' do
        assert_difference 'Activity.count', 4 do
          Ekylibre::FirstRun::Folder.new(Hajimari.root).load_company
        end
        created_activity = Activity.find_by(name: 'Vigne biologique')
        assert_equal 'vine_farming', created_activity.family
        assert_equal 'vitis', created_activity.cultivation_variety
        assert_equal 'vine', created_activity.reference_name
        assert_equal 'organic_farming', created_activity.production_system_name
        assert_equal Date.parse('2000-11-01'), created_activity.production_started_on
        assert_equal Date.parse('2000-10-31'), created_activity.production_stopped_on
        assert_equal 'perennial', created_activity.production_cycle
        assert_equal 0, created_activity.production_stopped_on_year
        assert_equal(-1, created_activity.production_started_on_year)
      end
    end
  end
end
