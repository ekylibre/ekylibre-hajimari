module Hajimari
  class TelepacFile
    attr_accessor :productor

    class << self
      def from_string(string)
        begin
          from_xml parse_xml(string)
        rescue StandardError
          raise StandardError.new 'Unable to handle provided telepac data'
        end
      end

      def from_xml(xml)
        begin
          productor_tag = xml.xpath('//xmlns:producteur').first
          productor = Hash.from_xml(productor_tag.xpath('xmlns:demandeur').to_xml).deep_symbolize_keys
          productor[:demandeur] ||= {}
          productor[:demandeur][:identification_individuelle] ||= {}
          productor[:demandeur][:identification_societe] ||= {}
          productor[:demandeur][:identification_societe][:associes] ||= {}
          if productor[:demandeur][:identification_societe][:associes][:associe]
            productor[:demandeur][:identification_societe][:associes] =
              productor[:demandeur][:identification_societe][:associes].delete(:associe)
          end

          productor[:identity] = if productor[:demandeur][:identification_individuelle].present?
                                   productor[:demandeur][:identification_individuelle][:identite].values.join(' ')
                                 elsif productor[:demandeur][:identification_societe].present?
                                   productor[:demandeur][:identification_societe][:exploitation]
                                 end

          productor[:numero_pacage] = productor_tag.attr('numero-pacage').to_s
          productor[:campagne] = productor_tag.attr('campagne').to_s

          productor[:islets] = read_islets(productor_tag)

          new productor
        rescue StandardError => error
          exception = StandardError.new('Unable to load Telepac data: malformed XML document')
          exception.set_backtrace error
          raise exception
        end
      end

      protected

        def read_islets(productor_tag)
          islets = []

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
            islets << islet.to_struct
          end

          # TODO: rewrite this ugly thing with a group_by
          towns = {}
          islets.each do |i|
            counter = towns.key?(i.commune) ? towns[i.commune] + 1 : 1
            i.name = "#{i.city_name} ##{counter}"
            towns[i.commune] = counter
          end

          islets.sort { |a, b| a.city_name <=> b.city_name }
        end

        def parse_xml(string)
          Rails.logger.info "Parsing telepac"

          Nokogiri::XML(string) do |config|
            config.strict.nonet.noblanks
          end
        end

        def city_name(insee_number)
          name = RegisteredPostalZone.find_by(code: insee_number)
          name.city_name if name
        end
    end

    def initialize(productor)
      @productor = productor
    end

    def islets
      productor[:islets]
    end

    # Returns land parcels of document
    def land_parcels
      islets.flat_map &:land_parcels
    end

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

    # TODO: Rewrite this! => I've try but need to pass campaign year in parameter for more accurate
    def cap_production(crop_code)
      for year in [2019, 2018, 2017]
        # get from lexicon if >= 2017
        if year >= 2017
          year_col = "cap_#{year}_crop_code"
          lexicon_production_nature = MasterProductionNature.where("#{year_col} = ?", crop_code).first
        end
        break if lexicon_production_nature.present?
      end
      lexicon_production_nature.present? ? lexicon_production_nature : nil
    end
  end
end
