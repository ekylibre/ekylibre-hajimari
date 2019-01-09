module Hajimari
  class BuildingDivision
    include ActiveModel::Validations

    attr_accessor :internal_id, :name, :geometry, :level, :removable

    validates :name, :geometry, :level, presence: true
    validates :removable, boolean: true
    validates :level, numericality: {only_integer: true}
    validates :internal_id, numericality: {only_integer: true}, allow_blank: true

    class << self
      def from_geojson(json)
        Hajimari::BuildingDivision.new(
            id: property(json, 'internal_id'),
            name: property(json, 'name'),
            level: property(json, 'level', 0),
            removable: property(json, 'removable', true),
            geometry: json.fetch('geometry', {}).fetch('coordinates', [])
        )
      end

      def property(feat, name, default = nil)
        feat.fetch('properties', {}).fetch(name, default)
      end
    end

    def initialize(id: nil, name:, geometry:, level: 0, removable: true)
      @internal_id = id
      @name = name
      @geometry = geometry
      @level = level
      @removable = removable
    end

    def as_json(options = {})
      GeoJSON.feat(properties_as_json, GeoJSON.poly(geometry))
    end

    private

    def properties_as_json
      json = {
          'name' => name,
          'level' => level,
          'removable' => removable
      }
      json['internal_id'] = internal_id if internal_id
      json
    end

  end
end
