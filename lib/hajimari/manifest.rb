module Hajimari
  class Manifest
    # Classes found in the manifests written by the wizard (dates of the
    # activities periods, symbols of the activity families, parameters hashes
    # written by former versions...)
    PERMITTED_CLASSES = [Date, Time, Symbol, BigDecimal, ActiveSupport::HashWithIndifferentAccess].freeze

    class << self
      # @return [Manifest]
      def load
        manifest = {}
        if manifest_file.exist?
          manifest = (YAML.safe_load_file(manifest_file, permitted_classes: PERMITTED_CLASSES, aliases: true) || {}).deep_symbolize_keys
        else
          FileUtils.mkdir_p manifest_file.dirname
        end
        new manifest_file, manifest
      end

      def load_with_defaults
        default_manifest = new(manifest_file, { preferences: { country: 'fr', language: 'fra', currency: 'EUR' } })
        default_manifest.deep_merge(load.data)
        default_manifest
      end

      def open
        raise 'Need block' unless block_given?

        manifest = load
        yield manifest
        manifest.write
      end

      def manifest_file
        Hajimari.root.join('manifest.yml')
      end
    end

    attr_accessor :data, :errors

    def initialize(path, data)
      @path = path
      @data = data
    end

    def valid?
      @errors = []
      [Welcome, CompanyInformation].each do |model|
        unless model.from_manifest(self, nil).valid?
          @errors << 'hajimari.validation.the_x_form_is_invalid'.t(step: "#{model.model_name.element.pluralize}_step".tl )
        end
      end
      @errors.empty?
    end

    def add_import(nature, file, name = nil)
      relative_path = file.relative_path_from(Hajimari.imports_dir)
      name ||= name_from_file relative_path

      @data[:imports] ||= {}
      @data[:imports][name] = {
        file: relative_path.to_s,
        nature: nature.to_s
      }
    end

    def remove_import(file)
      @data[:imports] = @data.fetch(:imports, {}).except(name_from_file(file).to_sym)
    end

    def remove_activities(activities)
      @data[:company][:activities] = @data[:company][:activities] - activities
    end

    def remove_vegetal_activities(activities)
      @data[:company][:vegetal_activities] = @data[:company][:vegetal_activities] - activities
    end

    def disable_defaults(nature)
      @data[:defaults] ||= {}
      @data[:defaults][nature] = false
    end

    def enable_defaults(nature)
      @data[:defaults] = @data.fetch(:defaults, {}).except(nature.to_sym)
    end

    def write
      File.write @path, @data.deep_stringify_keys.merge('version' => 2).to_yaml
    end

    def respond_to_missing?(name, include_private = false)
      @data.respond_to?(name, include_private) || super
    end

    def method_missing(method, *args, **options, &block)
      return @data.public_send(method, *args, **options, &block) if @data.respond_to?(method, false)

      super
    end

    def deep_merge(hash = {}, **options)
      @data = @data.deep_merge(hash.merge(options))
    end

    private

      def name_from_file(file)
        file.to_s.gsub '.', '_'
      end
  end
end
