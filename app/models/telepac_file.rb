# coding: utf-8
require 'nokogiri'

class TelepacFile < Hajimari::Import
  def self.find_or_initialize
    new('telepac_file.xml', :telepac_statement, run: false)
  end

  def infos
    return nil unless exist?
    return Hash.from_xml(read).deep_symbolize_keys
  rescue
    return nil
  end

  def valid?
    i = infos
    as_geojson(of: [:land_parcel_clusters], only: [:geometries]) and !i.nil? and i.try(:[], :producteurs) and i.try(:[], :producteurs).try(:fetch, :producteur)
  end

  def sanitize(xml)
    # TODO: validate telepac xml using xsd,xslt (if any)
    xml.to_s.squish
  end

  def extract_shapes(options = {})
    types = [:land_parcel_clusters, :land_parcels]
    options[:of] ||= types
    options[:to] ||= ''

    f = File.read(path)
    f = sanitize(f)

    doc = Nokogiri::XML(f, &:noblanks)

    options[:of] = [options[:of]] unless options[:of].is_a? Array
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
      shapes = land
    end

    if options[:to].equal? :xml
      shapes = shapes.to_xml
    elsif options[:to].equal? :string
      shapes = shapes.to_s
    end
    shapes
  end

  # TMP
  def to_hash
    doc = Hash.from_xml(File.read(telepac_file_file))
    doc.deep_symbolize_keys!
  end

  def as_geojson(options = {})
    geojson_features_collection = {}
    geojson_features = []

    extract_shapes(options).each do |node|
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

  def as_visualization(options = {})
    data = []
    cap = as_geojson(of: :land_parcels)
    cap[:features].each do |feature|
      item = {
          name: feature[:properties][:id],
          shape: feature[:geometry],
          production: transcode(feature[:properties][:code]).label_fr
      }
      data << item
    end
    data
  end

  def transcode(crop_code)
    capLandParcel = Struct.new(:main_crop_code)
    cap_land_parcel  = capLandParcel.new(crop_code)
    row = Ekylibre::Plugin::Cap::TelepacFile.find(cap_land_parcel)
    return row.first
  end

  def activities
    cap = as_geojson(of: :land_parcels)
    cap[:features].collect do |feature|
      feature[:properties][:code]
    end.uniq!.collect do | code |
      {name: code, label_fr: transcode(code).label_fr, family: :vegetal_crops, variety: transcode(code).variety}
    end
  end
end
