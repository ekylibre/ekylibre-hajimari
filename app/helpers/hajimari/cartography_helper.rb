# frozen_string_literal: true

module Hajimari
  # Markup of the Cartography maps of the wizard (former CartographyHelper of
  # the cartography gem, removed from the core): a div whose
  # data-cartography attribute holds the map configuration, layers and
  # series, read by hajimari/cartography_map.
  module CartographyHelper
    class Configuration
      def initialize(config = {})
        @config = config
      end

      def layer(name, serie, options = {})
        options[:label] ||= name.is_a?(String) ? name : name.tl(default: :"attributes.#{name}")
        name = name.to_s.parameterize.tr('-', '_') unless name.is_a?(Symbol)

        @config[:layers] ||= []
        @config[:layers] << { reference: name.to_s.camelcase(:lower) }.merge(options.merge(name: name, serie: serie.to_s.camelcase(:lower)))
      end

      def simple(name, serie = name, options = {})
        layer(name, serie, options.merge(type: :simple))
      end

      # Adds a serie of geo data (GeoJSON feature collection)
      def serie(name, feature_collection)
        @config[:series] ||= {}.with_indifferent_access
        @config[:series][name] = feature_collection
      end

      def to_json(*_args)
        @config.jsonize_keys.to_json
      end
    end

    def cartography(options = {}, html_options = {})
      config = Configuration.new(options)
      yield config if block_given?
      content_tag(:div, nil, html_options.deep_merge(data: { cartography: config.to_json }))
    end
  end
end
