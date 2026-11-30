module Hajimari
  class VegetalActivity
    include Ekylibre::Model
    include Activities::Colorable
    include ActiveModel::Validations
    include Hajimari::EnumeratedAttributes

    attr_accessor :variety, :id, :label_fr, :production_reference_name
    attr_writer :name, :life_duration, :start_state_of_production_year, :production_started_on_year, :production_stopped_on_year

    enumerated_attribute :production_system_name, in: Onoma::ProductionSystem.all.reject { |p|
                                                        %w[extensive_farming sustainable_agriculture].include?(p)
                                                      }, i18n_scope: ['nomenclatures.production_systems.items']
    enumerated_attribute :family, in: Onoma::ActivityFamily.all.select { |p|
                                        %w[plant_farming vine_farming].include?(p)
                                      }, i18n_scope: ['nomenclatures.activity_families.items']
    enumerated_attribute :production_cycle, in: %i[annual perennial], default: :annual, predicates: true,
                                            i18n_scope: ['enumerize.activity.production_cycle']

    validates :family, :production_reference_name,
              :production_started_on, :production_stopped_on, :production_stopped_on_year,
              :production_started_on_year, presence: true
    validates :production_started_on, :production_stopped_on, timeliness: { on_or_after: -> { Time.new(1, 1, 1).in_time_zone },
              on_or_before: -> { Time.zone.now + 100.years }, type: :date }, allow_blank: true
    validate :stopped_on_after_started_on
    validate :uniq_name

    class << self
      def all
        all_from_manifest.map{ |activity| new(activity) }
      end

      def remove(id)
        return false if all.select{ |activity| activity.id == id }.none?

        manifest = Manifest.load
        activities = all_from_manifest.reject! { |k| k.key?(:id) && k[:id] == id }
        manifest[:company][:vegetal_activities] = activities
        manifest.write
      end

      def get(id)
        all.find{ |resource| resource.id == id }
      end

      def add(vegetal_activity)
        vegetal_activities = all
        manifest = Manifest.load
        vegetal_activities.push(vegetal_activity)
        manifest[:company][:vegetal_activities] = vegetal_activities.map(&:attributes)
        manifest.write
        vegetal_activity
      end

      def all_from_manifest
        manifest = Manifest.load
        manifest[:company] ||= {}
        manifest[:company][:vegetal_activities] || []
      end
    end

    def uniq_name
      if VegetalActivity.all.any?{ |vegetal_activity| vegetal_activity.label_fr == name }
        errors.add(:name, :error_name_vegetal_activity)
      end
    end

    def production_cycle_length
      if production_started_on.present? &&
         production_stopped_on.present? &&
         production_started_on_year.present? &&
         production_stopped_on_year.present?

        production_stopped_on.change(year: production_stopped_on.year + production_stopped_on_year ) -
          production_started_on.change(year: production_started_on.year + production_started_on_year )
      end
    end

    def stopped_on_after_started_on
      if production_cycle_length.present? && production_cycle_length < 0
        errors.add :production_cycle, :start_date_before_end_date
      end
    end

    def land_parcels
      @land_parcels ||= Hajimari::LandParcel.all.select{ |land_parcel| land_parcel.activity_id == id }
    end

    def area
      area = land_parcels.sum(&:area)
      return area unless area.zero?

      Measure.new(0, :ha)
    end

    def name
      [Hajimari.lexicon_label(production, :fra), I18n.t(production_system_name, scope: %w[nomenclatures production_systems items]).split.last].join(' ')
    end

    def production
      MasterProduction.find_by(reference_name: production_reference_name)
    end

    def production_started_on=(value)
      if value.present?
        @production_started_on = value.to_date.change(year: 2000).to_s
      end
    end

    def production_stopped_on=(value)
      if value.present?
        @production_stopped_on = value.to_date.change(year: 2000).to_s
      end
    end

    def production_started_on
      @production_started_on&.to_date
    end

    def production_stopped_on
      @production_stopped_on&.to_date
    end

    def production_started_on_year
      @production_started_on_year&.to_i
    end

    def production_stopped_on_year
      @production_stopped_on_year&.to_i
    end

    def start_state_of_production_year
      return nil unless production.perennial?
      return 2 if production.reference_name == 'vine'

      production.start_states.first.year
    end

    def life_duration
      return nil unless production.perennial?

      production.life_duration.parts[:years]
    end

    def color
      self.class.color(family, production.specie)
    end

    def attributes
      {
        id: id,
        family: family,
        label_fr: label_fr || name,
        variety: production.specie,
        production_reference_name: production_reference_name,
        production_system_name: production_system_name,
        production_started_on: production_started_on,
        production_stopped_on: production_stopped_on,
        production_cycle: production_cycle,
        production_started_on_year: production_started_on_year,
        production_stopped_on_year: production_stopped_on_year,
        start_state_of_production_year: start_state_of_production_year,
        life_duration: life_duration
      }
    end

  end
end
