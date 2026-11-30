module Hajimari
  class Worker
    include ActiveModel::Validations

    attr_accessor :last_name
    attr_accessor :first_name
    attr_writer :type_human_name
    attr_accessor :type
    attr_accessor :id
    attr_accessor :contract

    validates :type, presence: true
    validates :id, presence: true
    validates :last_name, presence: true

    def initialize(attributes = {})
      assign_attributes(attributes)
      @id ||= Time.now.to_i.to_s + Time.now.usec.to_s
    end

    def assign_attributes(values)
      values.each do |k, v|
        send("#{k}=", v)
      end
    end

    def type_human_name
      @type_human_name = (Hajimari.lexicon_label(MasterVariant.of_families(:worker).find_by(reference_name: @type), I18n.locale) || @type.to_s.humanize) if @type.present?
    end

    def contract_human_name
      @contract_human_name = Hajimari.lexicon_label(MasterDoerContract.find_by(reference_name: @contract), I18n.locale) if @contract.present?
    end

    def as_json(*_args)
      hash = {}
      hash[:id] = @id
      hash[:first_name] = @first_name
      hash[:last_name] = @last_name
      hash[:type] = @type
      hash[:contract] = @contract
      hash
    end

  end
end
