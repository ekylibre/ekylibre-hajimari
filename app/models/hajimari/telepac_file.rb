require 'nokogiri'

module Hajimari
  class TelepacFile < Hajimari::Import

    def self.find_or_initialize
      new('telepac_cap_statement.xml', :telepac_v2018_cap_statements)
    end

    def infos
      productor
    end

    def valid?
      productor.present?
    # i = infos
    # as_geojson(of: [:land_parcel_clusters], only: [:geometries]) && !i.nil? && i.try(:[], :producteurs) && i.try(:[], :producteurs).try(:fetch, :producteur)
    rescue
      return false
    end

    def write(content)
      super(content)
      @productor = nil
    end

    def productor
      return @productor if @productor
      begin
        puts 'Parse TelePAC file'.green
        doc ||= Nokogiri::XML(File.read(path)) do |config|
          config.strict.nonet.noblanks
        end
      rescue
        return nil
      end
      return if doc.nil?
      productor_tag = doc.xpath('//xmlns:producteur').first
      @productor = Hash.from_xml(productor_tag.xpath('xmlns:demandeur').to_xml).deep_symbolize_keys
      @productor[:demandeur] ||= {}
      @productor[:demandeur][:identification_individuelle] ||= {}
      @productor[:demandeur][:identification_societe] ||= {}
      @productor[:demandeur][:identification_societe][:associes] ||= {}
      if @productor[:demandeur][:identification_societe][:associes][:associe]
        @productor[:demandeur][:identification_societe][:associes] =
          @productor[:demandeur][:identification_societe][:associes].delete(:associe)
      end

      @productor[:identity] = if @productor[:demandeur][:identification_individuelle].present?
                                @productor[:demandeur][:identification_individuelle][:identite].values.join(' ')
                              elsif @productor[:demandeur][:identification_societe].present?
                                @productor[:demandeur][:identification_societe][:exploitation]
                              end

      @productor[:numero_pacage] = productor_tag.attr('numero-pacage').to_s
      @productor[:campagne] = productor_tag.attr('campagne').to_s
      @productor[:islets] = []
      counters = {}
      productor_tag.xpath('xmlns:rpg/xmlns:ilot').each do |islet_tag|
        islet = {
          # internal_id: (Time.now.to_i.to_s(36) + Time.now.usec.to_s(36) + rand(1000).to_s(36)),
          internal_id: (Time.now.to_i.to_s + Time.now.usec.to_s),
          land_parcels: []
        }
        islet[:numero] = islet_tag.attr('numero-ilot')
        islet[:commune] = islet_tag.xpath('xmlns:commune').text.to_s

        srid = ::CAP::SRS.find_srid(islet[:commune])

        islet[:city_name] = city_name(islet[:commune])
        counters[islet[:commune]] ||= 0
        counters[islet[:commune]] += 1
        islet[:name] = "#{islet[:city_name]} ##{counters[islet[:commune]]}" # || islet[:numero]
        islet[:geometrie] = Charta.from_gml(islet_tag.xpath('xmlns:geometrie').children.to_xml.squish, srid)
        islet_tag.xpath('xmlns:parcelles/xmlns:parcelle').each do |plot_tag|
          plot = {}
          desc = plot_tag.xpath('xmlns:descriptif-parcelle')
          plot[:numero] = desc.attr('numero-parcelle').text
          plot[:code_culture] = desc.xpath('xmlns:culture-principale/xmlns:code-culture/text()').text
          if desc.xpath('xmlns:culture-principale/xmlns:precision').any?
            plot[:precision] = desc.xpath('xmlns:culture-principale/xmlns:precision/text()').text
          end
          plot[:geometrie] = Charta.from_gml(plot_tag.xpath('xmlns:geometrie').children.to_xml.squish, srid)
          islet[:land_parcels] << plot.to_struct
        end
        @productor[:islets] << islet.to_struct
      end
      @productor
    end

    # Returns islets of document
    def islets
      productor[:islets]
    end

    # Returns land parcels of document
    def land_parcels
      l = []
      islets.each do |i|
        l += i.land_parcels
      end
      l
    end

    # Sorts and rename islets
    def sort_islets!
      islets.sort! do |a, b|
        a_centroid = a.geometrie.centroid
        b_centroid = b.geometrie.centroid
        a_centroid[0] <=> b_centroid[0] && a_centroid[1] <=> b_centroid[1]
      end.sort! do |a, b|
        a.city_name <=> b.city_name
      end
      towns = {}
      islets.each do |i|
        counter = towns.key?(i.commune) ? towns[i.commune] + 1 : 1
        i.name = "#{i.city_name} ##{counter}"
        towns[i.commune] = counter
      end
    end

    # Export Islets as GeoJSON hash
    def islets_geojson
      features = islets.map do |islet|
        { type: 'Feature',
          properties: {
            internal_id: islet.internal_id,
            # id: islet.numero,
            name: islet.name,
            type: :cap_land_parcel_cluster,
            zipcode: islet.commune,
            removable: true
          }.reject { |_, v| v.nil? },
          geometry: islet.geometrie.transform(:WGS84).to_json_object }
      end
      { type: 'FeatureCollection', features: features }
    end

    def as_visualization
      land_parcels.map do |land_parcel|
        prod = cap_production(land_parcel.code_culture)
        next if prod.nil?
        {
          name: land_parcel.numero,
          shape: land_parcel.geometrie.transform(:WGS84).to_geojson,
          shapeColor: Activity.color(:plant_farming, prod.specie),
          production: prod.human_name["fra"]
        }
      end
    end

    def activities
      land_parcels.map(&:code_culture).uniq.map do |code|
        prod = cap_production(code)
        next if prod.nil?
        # add attributes for Lexicon
        { name: code, label_fr: prod.human_name["fra"], family: :plant_farming, variety: prod.specie }
      end.compact
    end

    protected

    def cap_production(crop_code)
      lexicon_production_nature = MasterProductionNature.where(cap_2018_crop_code: crop_code).first
      lexicon_production_nature ||= MasterProductionNature.where(cap_2017_crop_code: crop_code).first
      # abaci = CAP::TelepacFile.find({ main_crop_code: crop_code }.to_struct)
      lexicon_production_nature.present? ? lexicon_production_nature : nil
    end

    def city_name(insee_number)
      name = RegisteredPostalZone.find_by(code: insee_number)
      return name.city_name if name
    end
  end
end
