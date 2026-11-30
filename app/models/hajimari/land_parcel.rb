module Hajimari
  class LandParcel < GeoJsonModel
    attr_accessor :internal_id, :name, :nature, :shape, :cultivable_zone_id, :activity_id
    attr_writer :area

    class << self
      def from_geojson(json)
        Hajimari::LandParcel.new(
          internal_id: property(json, 'uuid') || property(json, 'internal_id'),
          name: property(json, 'name'),
          nature: property(json, 'nature'),
          cultivable_zone_id:  property(json, 'cultivable_zone_id'),
          activity_id: property(json, 'activity_id'),
          geojson_shape: json,
          area: property(json, 'area')
        )
      end

      def import
        name = :ekylibre_land_parcels_json
        Hajimari::Import.find_or_initialize(name.to_s, name, name: name)
      end
    end

    def initialize(internal_id:, name:, nature:,  area:, geojson_shape:, activity_id: nil, cultivable_zone_id: nil)
      @internal_id = internal_id
      @name = name
      @nature = nature
      @shape = Geo.from_geojson(geojson_shape)
      @area = area
      @activity_id = activity_id
      @cultivable_zone_id = cultivable_zone_id
    end

    def area
      Measure.new(@area.to_f, :square_meter).in(:hectare).round(2)
    end

    def as_json(options = {})
      GeoJSON.feat(properties_as_json, shape.to_json_object)
    end

    def activity
      Hajimari::VegetalActivity.get(activity_id)
    end

    private

      def properties_as_json
        {
          'name' => name,
          'nature' => nature,
          'area' => @area,
          'cultivable_zone_id' => cultivable_zone_id,
          'activity_id' => activity_id,
          'uuid' => internal_id,
        }
      end
  end
end
