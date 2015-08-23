class HajimariEquipment
  include ActiveModel::Validations

  attr_accessor :name
  attr_accessor :type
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

  def as_json
    hash = {}
    hash[:id] = @id
    hash[:name] = @name
    hash[:type] = @type
    hash
  end

end