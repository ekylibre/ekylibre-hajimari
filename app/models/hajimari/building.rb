module Hajimari
  class Building
    include ActiveModel::Validations

    attr_accessor :internal_id, :removable, :name, :divisions, :geometry

    validates :name, :divisions, :geometry, presence: true
    validates :removable, boolean: true
    validates :internal_id, numericality: {only_integer: true}, allow_blank: true
    validates :divisions, collection: true

    class << self
      def from_geojson_collection(json)
        case json.fetch('type', nil)
        when 'Feature'
          [from_geojson(json)]
        when 'FeatureCollection'
          json.fetch('features', []).map(&method(:from_geojson))
        else
          nil
        end
      end

      def from_geojson(json)
        Hajimari::Building.new(
            id: property(json, 'internal_id'),
            name: property(json, 'name'),
            removable: property(json, 'removable'),
            geometry: json.fetch('geometry', {}).fetch('coordinates', []),
            divisions: property(json, 'divisions', {}).fetch('features', []).map {|j| Hajimari::BuildingDivision.from_geojson j}
        )
      end

      def property(feat, name, default = nil)
        feat.fetch('properties', {}).fetch(name, default)
      end
    end

    def initialize(id: nil, removable: true, name:, divisions: [], geometry: [])
      @internal_id = id
      @removable = removable
      @name = name
      @geometry = geometry
      @divisions = divisions
    end

    def add_default_division
      divisions << Hajimari::BuildingDivision.new(
          name: I18n.t(:main_zone_of, zone: name, scope: 'labels'),
          geometry: geometry,
          removable: removable,
          level: 0
      )
    end

    def as_json(options = {})
      GeoJSON.feat(properties_as_json, GeoJSON.poly(geometry))
    end

    private

    def properties_as_json
      json = {
          'name' => name,
          'removable' => removable,
          'divisions' => GeoJSON.feat_collection(divisions)
      }
      json['internal_id'] = internal_id if internal_id
      json
    end

  end
end
