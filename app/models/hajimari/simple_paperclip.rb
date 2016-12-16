# == Paperclip without ActiveRecord
#
# Simple and lightweight object that can use Paperclip
module Hajimari
  class SimplePaperclip
    extend ActiveModel::Naming
    extend ActiveModel::Callbacks

    include ActiveModel::Validations
    include Paperclip::Glue

    # Paperclip required callbacks
    define_model_callbacks :save, only: [:after]
    define_model_callbacks :destroy, only: [:before, :after]

    # ActiveModel requirements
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
      obj
    end
  end
end
