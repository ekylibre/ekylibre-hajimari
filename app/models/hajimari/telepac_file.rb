module Hajimari
  class TelepacFile
    attr_accessor :productor

    class << self
      def from_string(string)
        begin
          from_xml parse_xml(string)
        rescue StandardError => e
          Rails.logger.warn e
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
          Rails.logger.warn error
          exception = StandardError.new('Unable to load Telepac data: malformed XML document')
          exception.set_backtrace error.backtrace
          raise exception
        end
      end

      protected

        # @param [String] insee_code
        # @return [Numeric]
        def find_srid(insee_code)
          dep = insee_code[0..2].to_s

          if dep == '976'
            2980
          else
            2154
          end
        end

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

            srid = find_srid(islet[:commune])

            islet[:city_name] = city_name(islet[:commune])
            counters[islet[:commune]] ||= 0
            counters[islet[:commune]] += 1
            islet[:name] = "#{islet[:city_name]} ##{counters[islet[:commune]]}" # || islet[:numero]
            islet[:geometrie] = Geo.from_gml(islet_tag.xpath('xmlns:geometrie').children.to_xml.squish, srid)
            islet_tag.xpath('xmlns:parcelles/xmlns:parcelle').each do |plot_tag|
              plot = {}
              desc = plot_tag.xpath('xmlns:descriptif-parcelle')
              plot[:numero] = desc.attr('numero-parcelle').text
              plot[:numero_ilot] = islet[:numero]
              plot[:numero_unique] = plot[:numero_ilot] + '-' + plot[:numero]
              plot[:internal_id] = Time.now.to_i.to_s + Time.now.usec.to_s
              plot[:code_culture] = desc.xpath('xmlns:culture-principale/xmlns:code-culture/text()').text
              if desc.xpath('xmlns:culture-principale/xmlns:precision').any?
                plot[:precision] = desc.xpath('xmlns:culture-principale/xmlns:precision/text()').text
              end
              plot[:geometrie] = Geo.from_gml(plot_tag.xpath('xmlns:geometrie').children.to_xml.squish, srid)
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
          Rails.logger.info 'Parsing telepac'

          Nokogiri::XML(string.encode('utf-8')) do |config|
            config.strict.nonet.noblanks
          end
        end

        def city_name(insee_number)
          name = RegisteredPostalCode.find_by(code: insee_number)
          if name
            name.city_name
          else
            insee_number.to_s
          end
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
      islets.flat_map(&:land_parcels)
    end

    def land_parcels_geojson
      features = []
      islets.each do |islet|
        islet.land_parcels.each do |land_parcel|
          prod = cap_production(land_parcel.code_culture)
          features << { type: 'Feature',
            properties: {
              name: land_parcel.numero_unique,
              nature: :cap_land_parcel_cluster,
              area: land_parcel.geometrie.transform(:WGS84).area,
              cultivable_zone_id: islet.internal_id,
              activity_id: prod.reference_name,
              uuid: land_parcel.internal_id
            }.reject { |_, v| v.nil? },
            geometry: land_parcel.geometrie.transform(:WGS84).to_json_object }
        end
      end
      { type: 'FeatureCollection', features: features }
    end

    def islets_geojson
      features = islets.map do |islet|
        { type: 'Feature',
          properties: {
            internal_id: islet.internal_id,
            uuid: islet.internal_id,
            # id: islet.numero,
            name: islet.name,
            area: islet.geometrie.transform(:WGS84).area,
            nature: :cap_land_parcel_cluster,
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
          name: land_parcel.numero_unique + ' | ' + in_ha(land_parcel.geometrie),
          shape: land_parcel.geometrie.transform(:WGS84).to_geojson,
          shapeColor: Activity.color(:plant_farming, prod.specie),
          production: Hajimari.lexicon_label(prod, Preference[:language])
        }
      end
    end

    def in_ha(geom)
      geom.transform(:WGS84).area.round(2).in(:square_meter).convert(:hectare).round(2).l(precision: 2)
    end

    def activities
      land_parcels.map(&:code_culture).uniq.map do |code|
        prod = cap_production(code)
        next if prod.nil?

        if prod.life_duration.present? && prod.life_duration.parts[:years].to_d > 1.0
          production_cycle = :perennial
        else
          production_cycle = :annual
        end

        # add attributes for Lexicon
        # { name: code, label_fr: Hajimari.lexicon_label(prod, :fra), family: :plant_farming, variety: prod.specie }
        {
          id: prod.reference_name,
          family: Activity.find_best_family(prod.specie)&.name,
          label_fr: Hajimari.lexicon_label(prod, :fra),
          variety: prod.specie,
          production_reference_name: prod.reference_name,
          production_system_name: 'intensive_farming',
          production_started_on: prod.started_on.change(year: 2000).to_s,
          production_stopped_on: prod.stopped_on.change(year: 2000).to_s,
          production_cycle: production_cycle,
          production_started_on_year: prod.started_on_year.to_i,
          production_stopped_on_year: prod.stopped_on_year.to_i,
          start_state_of_production_year: (production_cycle == :perennial ? 2 : nil),
          life_duration: prod.life_duration&.parts&.fetch(:years)
        }
      end.compact
    end

    # TODO: Rewrite this! => I've try but need to pass campaign year in parameter for more accurate
    def cap_production(crop_code)
      lexicon_production_nature = nil
      [2023, 2022, 2021, 2020, 2019, 2018, 2017].each do |year|
        lexicon_production_nature = MasterProduction.joins(:cap_codes)
          .where('master_crop_production_cap_codes.cap_code = ? AND master_crop_production_cap_codes.year = ?', crop_code, year)
          .first
        break if lexicon_production_nature.present?
      end
      if lexicon_production_nature.present?
        lexicon_production_nature
      else
        nil
      end
    end
  end
end
