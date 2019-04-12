module Hajimari
  class TelepacUpload
    include ActiveModel::Model

    attr_accessor :campaign, :upload_file, :telepac_file, :uploaded_data

    validates :campaign, exchanger: { transform: ->(obj, value) { obj.exchanger_name value } }
    validates :upload_file, presence: true

    validate do
      if upload_file.present? && telepac_file.nil?
        errors.add(:upload_file, :invalid_file)
      end
    end

    def attributes=(**attrs)
      attrs.each do |k, v|
        self.public_send :"#{k}=", v
      end
    end

    def upload_file=(file)
      @upload_file = file

      begin
        @uploaded_data = file.open.read.force_encoding('ISO-8859-1')
        @telepac_file = TelepacFile.from_string @uploaded_data
      rescue StandardError
        Rails.logger.info "Invalid file uploaded."
      end

    end

    def has_file?
      telepac_file.present?
    end

    def nature(year = self.campaign)
      "telepac_v#{year}_cap_statements"
    end
    alias exchanger_name nature

  end
end