require 'nokogiri'

class CapImport
  attr_reader :headers, :shapes

  # TODO: handle a File object instead of calling IO read/write directly
  def initialize(params = {})
    @params = params.symbolize_keys
    @headers = {}
    @shapes = nil
  end

  def cap_import_file
    @params[:file] || Hajimari.cap_import_file
  end

  def save(xml)
    File.write cap_import_file, xml
  end

  def exist?
    File.exist? cap_import_file
  end

  def valid?
    shapes(of: [:land_parcel_clusters], only: [:geometries])
    geometries = as_geojson

    geometries
  end

  def headers
    f = File.open(cap_import_file)
    doc = Nokogiri::XML(f)

    @headers = begin
                 Hash.from_xml(doc.css('demandeur').to_xml).deep_symbolize_keys!
               rescue
                 {}
               end
  end

  def sanitize(xml)
    # TODO: validate telepac xml using xsd,xslt (if any)

    xml.to_s.squish
  end

  def shapes(options = {})
    types = [:land_parcel_clusters, :land_parcels]
    options[:of] ||= types
    options[:to] ||= ''

    f = File.read(cap_import_file)

    f = sanitize(f)

    doc = Nokogiri::XML(f) do |config|
      config.options = Nokogiri::XML::ParseOptions::NOBLANKS
    end

    options[:of].to_a if options[:of].is_a? String

    if options[:of].is_a? Array
      land = nil

      if options[:of].include? :land_parcel_clusters
        land = doc.css('ilot')

        land.css('parcelles').unlink unless options[:of].include? :land_parcels

      else

        land = doc.css('parcelle') if options[:of].include? :land_parcels

      end

      if (options[:only].is_a?(Array) && options[:only].include?(:geometries)) || (options[:only].is_a?(String) && options[:only] == :geometries)
        land = land.css('geometrie').children
      end

      @shapes = land
    end

    if options[:to].equal? :xml
      @shapes = @shapes.to_xml
    elsif options[:to].equal? :string
      @shapes = @shapes.to_s
    else
      # as nokogiri xml nodeset
      @shapes
    end
  end

  # TMP
  def to_hash
    doc = Hash.from_xml(File.read(cap_import_file))
    doc.deep_symbolize_keys!
  end

  def as_geojson
    geojson_features_collection = {}
    geojson_features = []

    @shapes.each do |node|
      # TODO: refactor 'ilôt' and 'parcelles' tags
      if node.element? && node.name == 'ilot'
        geojson_feature = {}

        geometry = node.xpath('.//gml:Polygon')
        geometry.first['srsName'] = 'EPSG:2154'

        if ::Charta::GML.valid?(geometry)

          # properties
          internal_id = (Time.now.to_i.to_s + Time.now.usec.to_s)
          id = node.attribute('numero-ilot').value || nil
          type = :cap_land_parcel_cluster
          zipcode = node.css('commune').text || nil

          geojson_feature = {
            type: 'Feature',
            properties: {
              internal_id: internal_id,
              id: id,
              type: type,
              zipcode: zipcode,
              removable: false
            }.reject { |_, v| v.nil? },
            geometry: ::Charta::Geometry.new(geometry.to_xml, nil, 'gml').transform(:WGS84).to_geojson
          }.reject { |_, v| v.nil? }

          geojson_features << geojson_feature
        else
          return false
        end
      end

      if node.element? && node.name == 'parcelle'
        geojson_feature = {}

        geometry = node.xpath('.//gml:Polygon')
        geometry.first['srsName'] = 'EPSG:2154'

        if ::Charta::GML.valid?(geometry)

          # properties
          internal_id = (Time.now.to_i.to_s + Time.now.usec.to_s)
          id = begin
                 node.css('descriptif-parcelle').attribute('numero-parcelle').value
               rescue
                 nil
               end
          type = :cap_land_parcel
          code = begin
                   node.css('code-culture').text
                 rescue
                   nil
                 end

          geojson_feature = {
            type: 'Feature',
            properties: {
              internal_id: internal_id,
              id: id,
              type: type,
              code: code,
              removable: true
            }.reject { |_, v| v.nil? },
            geometry: ::Charta::Geometry.new(geometry.to_xml, nil, 'gml').transform(:WGS84).to_geojson
          }.reject { |_, v| v.nil? }

          geojson_features << geojson_feature
        else
          return false
        end
      end
    end
    geojson_features_collection = {
      type: 'FeatureCollection',
      features: geojson_features
    }

    geojson_features_collection
  end
end
