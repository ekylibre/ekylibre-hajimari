module Hajimari
  class Welcome
    include ActiveModel::Model
    include ActiveSupport::Callbacks
    include ActiveModel::Validations::Callbacks
    include Hajimari::EnumeratedAttributes

    class << self
      # @return [Hajimari::Welcome]
      def from_manifest(manifest, current_user)
        siren = manifest.fetch(:company, {})[:siren_number]
        preferences = manifest[:preferences] || {}
        preferences = preferences.slice(:country, :language)

        new(siren_number: siren, **preferences)
      end
    end

    enumerated_attribute :country, in: Onoma::Country.all, i18n_scope: ['nomenclatures.countries.items']
    enumerated_attribute :language, in: %i[eng fra], default: :fra

    attr_accessor :user, :siren_number

    validates :country, :language, presence: true
    validates :siren_number, length: { allow_nil: true, maximum: 9 }
    validates :siren_number, presence: { if: :in_france? }

    def in_france?
      country.present? && Hajimari::StepController::FRANCE_WITH_DOM.include?(country.to_sym)
    end

    def save
      return false unless valid?

      manifest = Manifest.load

      manifest.deep_merge!(preferences: to_preferences)

      manifest_written = manifest.write
      language_set = user.update(language: language)
      manifest_written && language_set
    end

    private

      def to_preferences
        {
          country: country
        }
      end
  end
end
