module Hajimari
  class Building < GeoJsonModel
    include ActiveModel::Validations

    attr_accessor :internal_id, :removable, :name, :divisions, :shape, :registered_building_id
    attr_writer :area

    validates :name, :divisions, :shape, presence: true
    validates :removable, boolean: true
    validates :divisions, collection: true
    validate :name_is_uniq

    class << self
      def from_geojson(json)
        Hajimari::Building.new(
          internal_id: property(json, 'uuid') || property(json, 'internal_id'),
          name: property(json, 'name'),
          removable: property(json, 'removable'),
          registered_building_id: property(json, 'registered_building_id'),
          geojson_shape: json,
          area: property(json, 'area'),
          divisions: property(json, 'divisions', {}).fetch('features', []).map {|j| Hajimari::BuildingDivision.from_geojson j}
        )
      end

      def import
        name = :ekylibre_buildings_json
        Hajimari::Import.find_or_initialize(name.to_s, name, name: name)
      end
    end

    def initialize(internal_id:, removable: true, name:, area:, divisions: [], geojson_shape:, registered_building_id:)
      @internal_id = internal_id
      @removable = removable
      @name = name
      @shape = Geo.from_geojson(geojson_shape)
      @area = ((area.present? && area.to_f.zero?) ? @shape.area : area)
      @divisions = divisions
      @registered_building_id = registered_building_id
    end

    def add_default_division
      divisions << Hajimari::BuildingDivision.new(
        name: I18n.t(:main_zone_of, zone: name, scope: 'labels'),
        geojson_shape: shape.to_json_object,
        removable: removable,
        level: 0
      )
    end

    def area
      Measure.new(@area.to_f, :square_meter).in(:square_meter).round(2)
    end

    def as_json(options = {})
      GeoJSON.feat(properties_as_json, shape.to_json_object)
    end

    def attributes
      {
        internal_id: internal_id,
        area: @area,
        name: name,
        geojson_shape: shape.to_json_object
      }
    end

    def name_is_uniq
      if self.class.all.any?{ |cz| cz.name == name }
        errors.add(:name, :already_taken)
      end
    end

    private

      def properties_as_json
        {
          'uuid' => internal_id,
          'name' => name,
          'removable' => removable,
          'area' => @area,
          'divisions' => GeoJSON.feat_collection(divisions.map(&:as_json)),
          'registered_building_id' => registered_building_id
        }
      end

  end
end
