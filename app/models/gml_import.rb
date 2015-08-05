require 'nokogiri'

class GmlImport
  attr_reader :shapes

  #TODO: handle a File object instead of calling IO read/write directly
  def initialize(params = {})
    @params = params.symbolize_keys
    @shapes = nil
  end

  def gml_import_file
    @params[:file] || Hajimari.gml_import_file
  end

  def save(xml)
    File.write self.gml_import_file, xml
  end

  def exist?
    File.exist?(self.gml_import_file)
  end

  def valid?
    self.shapes
    geometries = self.as_wrapped_gml

    ::Charta::GML.valid?(geometries)

  end

  def sanitize(xml)

    xml.to_s.squish
  end

  def shapes(options = {})

    options[:to] ||= ''

    f = File.read(self.gml_import_file)

    f = self.sanitize(f)

    doc = Nokogiri::XML(f) do |config|
      config.options = Nokogiri::XML::ParseOptions::NOBLANKS
    end

    # no filter needed for now, see capImport shape method for example
    @shapes = doc.root

    if options[:to].equal? :xml
      @shapes = @shapes.to_xml
    elsif options[:to].equal? :string
      @shapes = @shapes.to_s
    else
      #as nokogiri xml nodeset
      @shapes
    end

  end


  def as_wrapped_gml

    #work on a copy to keep original
    dup = Nokogiri::XML::Document.new
    node_set = Nokogiri::XML::NodeSet.new(dup)
    multi_surface = Nokogiri::XML::Node.new 'gml:MultiSurface', dup
    multi_surface['srsName'] = 'EPSG:2154'

    if @shapes.is_a?(Nokogiri::XML::Element)
      surface_member = Nokogiri::XML::Node.new 'gml:surfaceMember', dup
      surface_member << @shapes
      multi_surface << surface_member
    end

    node_set << multi_surface
    dup << node_set
    dup.root.to_xml
  end

end