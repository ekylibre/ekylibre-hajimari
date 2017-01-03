class HajimariImport
  extend ActiveModel::Naming
  extend ActiveModel::Callbacks

  include ActiveModel::Validations
  include Paperclip::Glue

  define_model_callbacks :save, only: [:after]
  define_model_callbacks :destroy, only: [:before, :after]

  attr_accessor :id, :import_file_name

  has_attached_file :import,
     path: ":private/plugins/hajimari/imports/:id/:filename"

  do_not_validate_attachment_file_type :import

  def initialize
    @id = SecureRandom.uuid
  end

  def to_model
    self
  end

  def valid?()      true end
  def new_record?() true end
  def destroyed?()  true end

  def errors
    obj = Object.new
    def obj.[](key)         [] end
    def obj.full_messages() [] end
    def obj.any?()          false end
    obj
  end

  def save
    run_callbacks :save do
    end
  end

  def destroy
    run_callbacks :destroy do
    end
  end
end
