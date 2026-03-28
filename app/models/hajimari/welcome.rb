module Hajimari
  class Welcome
    include ActiveModel::Model
    include ActiveSupport::Callbacks
    include ActiveModel::Validations::Callbacks
    extend Enumerize

    class << self
      # @return [Hajimari::Welcome]
      def from_manifest(manifest, current_user)
        siren = manifest.fetch(:company, {})[:siren_number]
        preferences = manifest[:preferences] || {}
        preferences = preferences.slice(:country, :language)

        new(siren_number: siren, **preferences)
      end
    end

    enumerize :country, in: Onoma::Country, i18n_scope: ['nomenclatures.countries.items']
    enumerize :language, in: %i[eng fra], default: :fra

    attr_accessor :user, :siren_number, :country, :language

    validates :country, :language, presence: true
    validates :siren_number, length: { allow_nil: true, maximum: 9 }
    validates :siren_number, presence: { if: :in_france? }

    def in_france?
      Hajimari::StepController::FRANCE_WITH_DOM.include? country.to_sym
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
