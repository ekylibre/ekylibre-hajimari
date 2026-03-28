module Hajimari
  module Saassy
    def self.ekyviti?
      return ::Saassy.product_category == 'ekyviti' if defined?(::Saassy)

      Preference.get(:saassy_product_name, nil, :boolean)&.value&.split('-')&.first == 'ekyviti'
    end

    def self.locked?
      return ::Saassy.locked? if defined?(::Saassy)

      Preference.get(:saassy_locked, nil, :boolean)&.value
    end

    def self.trial_expired?
      return ::Saassy.trial_expired? if defined?(::Saassy)

      Preference.get(:saassy_trial_expired, nil, :boolean)&.value
    end
  end
end
