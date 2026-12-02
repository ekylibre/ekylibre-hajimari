require 'test_helper'

module Hajimari
  class CultivableZoneTest < ActiveSupport::TestCase
    include FixtureFilesRestoration

    ZONE_ID = 'd4f262a2-dfb6-4ff8-bf37-df710ab28fd2'.freeze

    test '#all return an array of multiple instance' do
      assert_equal Array, Hajimari::CultivableZone.all.class
      assert_equal 9, Hajimari::CultivableZone.all.count
    end

    test '#remove' do
      assert Hajimari::CultivableZone.remove(ZONE_ID)
      assert_equal 8, Hajimari::CultivableZone.all.count
      assert_nil Hajimari::CultivableZone.get(ZONE_ID)
    end

    test '#add' do
      feature = {
        'type' => 'Feature',
        'properties' => {
          'internal_id' => '1593616299141',
          'removable' => true,
          'name' => 'fzefezfze'
        },
        'geometry' => {
          'type' => 'Polygon',
          'coordinates' => [[
            [0.369415, 46.461512],
            [-3.2341, 45.082248],
            [2.566681, 44.11224],
            [2.47879, 46.340291],
            [0.369415, 46.461512]
          ]]
        }
      }
      Hajimari::CultivableZone.add(feature)
      assert_equal 10, Hajimari::CultivableZone.all.count
      assert_equal 'fzefezfze', Hajimari::CultivableZone.get('1593616299141').name
    end

    test '#update' do
      Hajimari::CultivableZone.update(ZONE_ID, removable: true, name: 'nouveau nom')
      assert_equal 'nouveau nom', Hajimari::CultivableZone.get(ZONE_ID).name
    end
  end
end
