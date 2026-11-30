module Hajimari
  class CompanyInformation
    include ActiveModel::Model
    include ActiveSupport::Callbacks
    include ActiveModel::Validations::Callbacks
    include Hajimari::EnumeratedAttributes

    class << self
      # @return [Hajimari::Welcome]
      def from_manifest(manifest, current_user)
        company = manifest[:company] || {}
        company = {
          company_name: company[:name],
          company_creation_date: company[:born_at],
          siret_number: company[:siret_number],
          activity_code: company[:activity_code],
          vat_number: company[:vat_number],
          address: company[:mail_line_4],
          city: company[:mail_line_6],
          phone_number: company[:phone],
          centroid: company[:centroid],
          user: current_user,
          company_first_financial_year_ends_on: company[:first_financial_year_ends_on]
        }

        preferences = manifest[:preferences] || {}
        preferences = preferences.slice(:country, :language, :currency, :accounting_system, :account_number_digits, :fiscal_position)

        new(**company, **preferences)
      end
    end

    enumerated_attribute :accounting_system, in: Onoma::AccountingSystem.with_fiscal_position.map { |i| i.name.to_s },
                                             i18n_scope: ['nomenclatures.accounting_systems.items']
    enumerated_attribute :fiscal_position, in: Onoma::FiscalPosition.all, i18n_scope: ['nomenclatures.fiscal_positions.items']
    enumerated_attribute :country, in: Onoma::Country.all, i18n_scope: ['nomenclatures.countries.items']
    enumerated_attribute :currency, in: Onoma::Currency.all, i18n_scope: ['nomenclatures.currencies.items']
    enumerated_attribute :account_number_digits, in: (8..14).to_a
    enumerated_attribute :language, in: %i[eng fra], default: :fra

    attr_accessor :user, :company_name, :company_creation_date, :siret_number, :siren_number,
                  :address, :city, :phone_number,
                  :company_first_financial_year_ends_on,
                  :vat_number, :activity_code

    attr_writer :centroid

    validates :company_name, :company_creation_date, :account_number_digits,
              :address, :city, :phone_number, :country, :language,
              :currency, :company_first_financial_year_ends_on, :accounting_system, presence: true

    validates :siret_number, length: { allow_nil: true, maximum: 14 }
    validates :siret_number, presence: { if: :in_france? }, siret_format: { if: :in_france? }
    validates :fiscal_position, presence: { if: :in_france? }

    validates :company_creation_date, :company_first_financial_year_ends_on, presence: true, allow_blank: true
    validates :company_first_financial_year_ends_on, date_is_end_of_month: true, allow_blank: true

    before_validation do
      if siret_number.present?
        self.siret_number = siret_number.gsub(/\D/, '')
      end
    end

    def in_france?
      country.present? && Hajimari::StepController::FRANCE_WITH_DOM.include?(country.to_sym)
    end

    def save(validate: true)
      return false if validate && !valid?

      manifest = Manifest.load

      manifest.deep_merge!(preferences: to_preferences)
      manifest.deep_merge!(company: to_company)
      manifest.write
    end

    def centroid
      if @centroid && @centroid[:lat] && @centroid[:lng]
        @centroid
      end
    end

    private

      def to_preferences
        {
          country: country,
          language: language,
          currency: currency,
          accounting_system: accounting_system,
          fiscal_position: fiscal_position,
          account_number_digits: account_number_digits
        }
      end

      def to_company
        attributes = {
          name: company_name,
          born_at: company_creation_date,
          siret_number: siret_number,
          phone: phone_number,
          mail_line_4: address,
          mail_line_6: city,
          first_financial_year_ends_on: company_first_financial_year_ends_on,
          activity_code: activity_code,
          vat_number: vat_number
        }
        attributes[:centroid] = centroid if centroid.present?
        attributes[:siren_number] = siren_number if siren_number.present?
        attributes
      end
  end
end
