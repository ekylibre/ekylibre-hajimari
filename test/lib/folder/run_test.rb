require 'test_helper'

module Ekylibre
  module Folder
    class RunTest < Ekylibre::Testing::ApplicationTestCase::WithFixtures
      setup do
        Rails.application.load_tasks
        tenant = 'hajimari_first_run'
        Ekylibre::Tenant.drop(tenant) if Ekylibre::Tenant.exist?(tenant)
        ENV['TENANT'] = tenant
        ::Rake::Task['tenant:init'].execute
        Ekylibre::Tenant.switch!(tenant)
      end

      test 'create the right number of records' do
        Ekylibre::FirstRun::Folder.new(Hajimari.root).run

        assert_equal 4, Activity.count, 'Create the right number of activity'
        assert_equal 8, ActivityProduction.count, 'Create the right number of activity production'
        assert_equal 8, LandParcel.count, 'Create the right number of land parcel'
        assert_equal 9, CultivableZone.count, 'Create the right number of cultivable zone'
      end
    end
  end
end
