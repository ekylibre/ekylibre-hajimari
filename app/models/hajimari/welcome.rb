module Hajimari
  class Welcome
    include ActiveModel::Model
    include ActiveSupport::Callbacks
    include ActiveModel::Validations::Callbacks

    attr_accessor :user, :company_name, :company_creation_date, :siret_number,
                  :address, :city, :phone_number, :country, :language,
                  :currency, :company_financial_year_start_at

    validates :company_name, :company_creation_date, :siret_number,
              :address, :city, :phone_number, :country, :language,
              :currency, presence: true
    validates :siret_number, siret_format: true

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
        financial_year_start_at: company_financial_year_start_at
      }
    end
  end
end
