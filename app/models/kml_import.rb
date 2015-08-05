require 'nokogiri'

class KmlImport
  attr_reader :shapes

  #TODO: handle a File object instead of calling IO read/write directly
  def initialize(params = {})
    @params = params.symbolize_keys
    @shapes = nil
  end

  def kml_import_file
    @params[:file] || Hajimari.kml_import_file
  end

  def save(xml)
    File.write self.kml_import_file, xml
  end

  def exist?
    File.exist?(self.kml_import_file)
  end

  def valid?
    self.shapes
    geometries = self.as_wrapped_kml

    ::Charta::KML.valid?(geometries)

  end

  def sanitize(xml)

    xml.to_s.squish
  end

  def shapes(options = {})

    options[:to] ||= ''

    f = File.read(self.kml_import_file)

    f = self.sanitize(f)

    doc = Nokogiri::XML(f) do |config|
      config.options = Nokogiri::XML::ParseOptions::NOBLANKS
    end

    @shapes = doc.css('Polygon')

    if options[:to].equal? :xml
      @shapes = @shapes.to_xml
    elsif options[:to].equal? :string
      @shapes = @shapes.to_s
    else
      #as nokogiri xml nodeset
      @shapes
    end

  end


  def as_wrapped_kml

    #work on a copy to keep original
    dup = Nokogiri::XML::Document.new
    node_set = Nokogiri::XML::NodeSet.new(dup)
    multi_surface = Nokogiri::XML::Node.new 'MultiGeometry', dup
    multi_surface['srsName'] = 'EPSG:2154'
    multi_surface['xmlns'] = 'http://www.opengis.net/kml/2.2'

    @shapes.each do |node|
      multi_surface << node
    end

    node_set << multi_surface
    dup << node_set
    dup.root.to_xml
  end

end