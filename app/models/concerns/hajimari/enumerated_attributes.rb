# frozen_string_literal: true

module Hajimari
  # Enumerated attributes of the plain Ruby models of the wizard (former
  # enumerize declarations). Ekylibre::Record::HasEnum works with Active Record
  # attributes only, so the values are stored in instance variables here, but
  # the definitions are the HasEnum ones: the reader returns translatable
  # values (+country.text+), +Model.country.values/options+ list them and
  # +enum_attributes+ lets the forms render them as selects.
  module EnumeratedAttributes
    extend ActiveSupport::Concern

    included do
      class_attribute :enum_attributes, instance_writer: false, default: {}.freeze
    end

    class_methods do
      # Options:
      # - in: the values
      # - default: value read while none is set
      # - predicates: true defines <value>? methods
      # - i18n_scope: scope(s) where to find the translations of values
      def enumerated_attribute(name, **options)
        name = name.to_s
        values = Array(options.fetch(:in)).map(&:to_s).uniq
        attribute = Ekylibre::Record::HasEnum::Attribute.new(self, name, values, default: options[:default], i18n_scope: options[:i18n_scope])
        self.enum_attributes = enum_attributes.merge(name => attribute).freeze

        define_singleton_method(name) { attribute }

        define_method(name) do
          raw = instance_variable_get("@#{name}")
          raw.nil? ? attribute.default_value : attribute.find_value(raw)
        end

        define_method("#{name}=") do |value|
          instance_variable_set("@#{name}", value.blank? ? nil : value.to_s)
        end

        define_method("#{name}_text") do
          public_send(name)&.text
        end

        if options[:predicates]
          values.each do |value|
            define_method("#{value}?") { public_send(name) == value }
          end
        end

        validate do
          raw = instance_variable_get("@#{name}")
          errors.add(name, :inclusion, value: raw) if raw.present? && !values.include?(raw)
        end

        attribute
      end
    end
  end
end
