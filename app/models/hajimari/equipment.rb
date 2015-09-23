module Hajimari
  class Equipment
    include ActiveModel::Validations

    attr_accessor :name
    attr_reader :type_human_name
    attr_accessor :type
    attr_accessor :zone
    attr_accessor :id

    validates :name, presence: true
    validates :type, presence: true
    validates :id, presence: true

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
      @type_human_name = Nomen::ProductNatureVariant.find(@type).human_name if @name.present?
    end

    def as_json(*_args)
      hash = {}
      hash[:id] = @id
      hash[:name] = @name
      hash[:type] = @type
      hash[:zone] = @zone
      hash
    end
  end
end
