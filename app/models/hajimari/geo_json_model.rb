module Hajimari
  class GeoJSONModel
    include Ekylibre::Model

    class << self
      def from_geojson_collection(json)
        case json.fetch('type', nil)
        when 'Feature'
          [from_geojson(json)]
        when 'FeatureCollection'
          json.fetch('features', []).map(&method(:from_geojson))
        else
          []
        end
      end

      def property(feat, name, default = nil)
        feat.fetch('properties', {}).fetch(name, default)
      end

      def all
        from_geojson_collection(import.read_geojson || {})
      end

      def remove(id)
        return false if all.select{ |r| r.internal_id == id }.none?

        ressources = all.reject!{ |r| r.internal_id == id }.map(&:as_json)
        import.data = { type: 'FeatureCollection', features: ressources }.to_json
        true
      end

      def add(json_feature)
        ressources = all
        ressources.push(from_geojson(json_feature))
        import.data = { type: 'FeatureCollection', features: ressources.map(&:as_json) }.to_json
      end

      def update(id, attributes)
        ressource = get(id)
        attributes.each do |key, value|
          ressource.send("#{key}=", value)
        end
        remove(id)
        add(ressource.as_json)
      end

      def get(id)
        all.select{ |r| r.internal_id == id }.first
      end
    end
  end
end
