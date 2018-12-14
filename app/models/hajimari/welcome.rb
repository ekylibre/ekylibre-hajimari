module Hajimari
  class Welcome
    include ActiveModel::Model
    include ActiveSupport::Callbacks
    include ActiveModel::Validations::Callbacks
    extend Enumerize

    enumerize :country, in: Nomen::Country, i18n_scope: ["nomenclatures.countries.items"]
    enumerize :currency, in: Nomen::Currency, i18n_scope: ["nomenclatures.currencies.items"]

    attr_accessor :user, :company_name, :company_creation_date, :siret_number,
                  :address, :city, :phone_number, :country, :language,
                  :currency, :company_first_financial_year_ends_on

    validates :company_name, :company_creation_date, :siret_number,
              :address, :city, :phone_number, :country, :language,
              :currency, presence: true
    validates :siret_number, siret_format: true

    validates :company_creation_date, :company_first_financial_year_ends_on, date_format: true, allow_blank: true
    validates :company_first_financial_year_ends_on, date_is_end_of_month: true, allow_blank: true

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
        currency: currency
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

    def correct_financial_year_ends_at_format
      unless Date.parse(company_first_financial_year_ends_on) == Date.parse(company_first_financial_year_ends_on).end_of_month
        errors.add(:company_first_financial_year_ends_on, :invalid)
      end
    end

  end
end
