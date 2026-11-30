module Hajimari
  class CultivableZone < GeoJsonModel

    attr_accessor :internal_id, :nature, :removable, :name, :shape, :registered_crop_zone_id
    attr_writer :area

    validate :name_is_uniq

    class << self
      def from_geojson(json)
        Hajimari::CultivableZone.new(
          internal_id: property(json, 'uuid') || property(json, 'internal_id'),
          name: property(json, 'name'),
          removable: property(json, 'removable'),
          nature: property(json, 'nature'),
          geojson_shape: json,
          area: property(json, 'area'),
          registered_crop_zone_id: property(json, 'registered_crop_zone_id')
        )
      end

      def import
        name = :ekylibre_cultivable_zones_json
        Hajimari::Import.find_or_initialize(name.to_s, name, name: name)
      end
    end

    def initialize(internal_id:, name:, nature:, area:, geojson_shape:, registered_crop_zone_id:, removable: true)
      @internal_id = internal_id
      @removable = removable
      @nature = nature
      @name = name
      @shape = Geo.from_geojson(geojson_shape)
      @area = area
      @registered_crop_zone_id = registered_crop_zone_id
    end

    def area
      Measure.new(@area.to_f, :square_meter).in(:hectare).round(2)
    end

    def as_json(_options = {})
      GeoJSON.feat(properties_as_json, shape.to_json_object)
    end

    def attributes
      {
        internal_id: internal_id,
        area: @area,
        name: name,
        nature: nature,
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
          'nature' => nature,
          'removable' => removable,
          'area' => @area,
          'registered_crop_zone_id' => registered_crop_zone_id
        }
      end
  end
end
