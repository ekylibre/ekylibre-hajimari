require 'test_helper'

module Hajimari
  class LandParcelTest < ActiveSupport::TestCase
    include FixtureFilesRestoration

    test '#activity return associated activity' do
      land_parcel = Hajimari::LandParcel.all.first
      assert_nil land_parcel.activity

      activity = Hajimari::VegetalActivity.all.first
      land_parcel.activity_id = activity.id
      assert_equal Hajimari::VegetalActivity, land_parcel.activity.class
      assert_equal activity.id, land_parcel.activity.id
    end
  end
end
