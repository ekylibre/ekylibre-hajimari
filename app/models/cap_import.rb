require 'nokogiri'

class CapImport
  attr_reader :headers, :shapes

  #TODO: handle a File object instead of calling IO read/write directly
  def initialize(params = {})
    @params = params.symbolize_keys
    @headers = {}
    @shapes = nil
  end

  def cap_import_file
    @params[:file] || Hajimari.cap_import_file
  end

  def save(xml)
    File.write self.cap_import_file, xml
  end

  def exist?
    File.exist? self.cap_import_file
  end

  def valid?
    self.shapes({of: [:land_parcel_clusters], only: [:geometries]})
    geometries = self.as_wrapped_gml

    ::Charta::GML.valid?(geometries)

  end

  def headers
    f = File.open(self.cap_import_file)
    doc = Nokogiri::XML(f)

    @headers = Hash.from_xml(doc.css('demandeur').to_xml).deep_symbolize_keys! rescue {}
  end

  def sanitize(xml)
    #TODO: validate telepac xml using xsd,xslt (if any)

    xml.to_s.squish
  end

  def shapes(options = {})

    types = [:land_parcel_clusters, :land_parcels]
    options[:of] ||= types
    options[:to] ||= ''

    f = File.read(self.cap_import_file)

    f = self.sanitize(f)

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

        if options[:of].include? :land_parcels
          land = doc.css('parcelles')
        end

      end

      if (options[:only].is_a? Array and options[:only].include? :geometries) or (options[:only].is_a? String and options[:only] ==  :geometries)
        land = land.css('geometrie').children
      end

      @shapes = land
    end

    if options[:to].equal? :xml
      @shapes = @shapes.to_xml
    elsif options[:to].equal? :string
      @shapes = @shapes.to_s
    else
      #as nokogiri xml nodeset
      @shapes
    end
  end


  #TMP
  def to_hash
    doc = Hash.from_xml(File.read(self.cap_import_file))
    doc.deep_symbolize_keys!
  end

  def as_wrapped_gml

    #work on a copy to keep original
    dup = Nokogiri::XML::Document.new
    node_set = Nokogiri::XML::NodeSet.new(dup)
    multi_surface = Nokogiri::XML::Node.new 'gml:MultiSurface', dup
    multi_surface['srsName'] = 'EPSG:2154'

    @shapes.each do |node|
      surface_member = Nokogiri::XML::Node.new 'gml:surfaceMember', dup
      surface_member << node
      multi_surface << surface_member
    end

    node_set << multi_surface
    dup << node_set
    dup.to_xml
  end

end