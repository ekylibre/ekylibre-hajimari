module Hajimari
  class CultivableZoneTest < ActiveSupport::TestCase
    test '#all return an array of multiple instance' do
      assert_equal Array, Hajimari::CultivableZone.all.class
      assert_equal 12, Hajimari::CultivableZone.all.count
    end

    test '#remove' do
      Hajimari::CultivableZone.remove('1fdf474a-66b5-4074-a890-a88479cbc586')
      assert_equal 11, Hajimari::CultivableZone.all.count
    end

    test '#add' do
      feature = {
        type: 'Feature',
        properties: {
          internal_id: '1593616299141',
          removable: true,
          name: 'fzefezfze'
        },
        geometry: {
            type: 'Polygon',
            coordinates: [
              [
                [0.369415, 46.461512],
                [-3.2341, 45.082248],
                [2.566681, 44.11224],
                [2.47879, 46.340291],
                [0.369415, 46.461512]
              ]
            ]
        }
    }
      Hajimari::CultivableZone.add(feature)
      assert_equal 5, Hajimari::CultivableZone.all.count
    end

    test '#update' do
      Hajimari::CultivableZone.update('1fdf474a-66b5-4074-a890-a88479cbc586', removable: true, name: 'nouveau nom')
      assert_equal 'nouveau nom', Hajimari::CultivableZone.get('1fdf474a-66b5-4074-a890-a88479cbc586').name
    end

    teardown do
      datasource_path = Hajimari::CultivableZone.import.path
      FileUtils.cp(datasource_path.to_s+'.backup', datasource_path )
    end
  end
end
