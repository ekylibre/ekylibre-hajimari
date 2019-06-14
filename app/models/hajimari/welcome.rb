module Hajimari
  class Welcome
    include ActiveModel::Model
    include ActiveSupport::Callbacks
    include ActiveModel::Validations::Callbacks

    extend Enumerize

    enumerize :accounting_system, in: Nomen::AccountingSystem.with_fiscal_position.map {|i| i.name.to_s}, i18n_scope: ["nomenclatures.accounting_systems.items"]
    enumerize :fiscal_position, in: Nomen::FiscalPosition, i18n_scope: ["nomenclatures.fiscal_positions.items"]
    enumerize :country, in: Nomen::Country, i18n_scope: ["nomenclatures.countries.items"]
    enumerize :currency, in: Nomen::Currency, i18n_scope: ["nomenclatures.currencies.items"]
    enumerize :account_number_digits, in: [8, 10]

    attr_accessor :user, :company_name, :company_creation_date, :siret_number,
                  :address, :city, :phone_number, :country, :language,
                  :currency, :company_first_financial_year_ends_on,
                  :accounting_system, :fiscal_position, :account_number_digits

    validates :company_name, :company_creation_date, :account_number_digits,
              :address, :city, :phone_number, :country, :language,
              :currency, :company_first_financial_year_ends_on, :accounting_system, presence: true

    validates :siret_number, length: { allow_nil: true, maximum: 14 }
    validates :siret_number, presence: { if: :in_france? }, siret_format: { if: :in_france? }
    validates :fiscal_position, presence: { if: :in_france? }

    validates :company_creation_date, :company_first_financial_year_ends_on, date_format: true, allow_blank: true
    validates :company_first_financial_year_ends_on, date_is_end_of_month: true, allow_blank: true

    before_validation do
      self.siret_number = siret_number.gsub(/\D/, '')
    end

    def in_france?
      Hajimari::StepController::FRANCE_WITH_DOM.include? country.to_sym
    end

    def save
      return false unless valid?
      manifest = Hajimari.load_manifest

      manifest.deep_merge!(preferences: to_preferences)
      manifest.deep_merge!(company: to_company)

      manifest_written = Hajimari.write_manifest(manifest)
      language_set = user.update(language: language)
      manifest_written && language_set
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
      {
        name: company_name,
        born_at: company_creation_date,
        siret_number: siret_number,
        phone: phone_number,
        mail_line_4: address,
        mail_line_6: city,
        first_financial_year_ends_on: company_first_financial_year_ends_on
      }
    end
  end
end
