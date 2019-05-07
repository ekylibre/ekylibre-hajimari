module Hajimari
  class Manifest
    class << self
      def load
        manifest = {}
        if manifest_file.exist?
          manifest = YAML.load_file(manifest_file).deep_symbolize_keys
        else
          FileUtils.mkdir_p manifest_file.dirname
        end
        new manifest_file, manifest
      end

      def open
        raise 'Need block' unless block_given?
        manifest = load
        yield manifest
        manifest.write
      end

      def manifest_file
        Hajimari.root.join("manifest.yml")
      end
    end

    attr_accessor :data

    def initialize(path, data)
      @path = path
      @data = data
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

    def write
      File.write @path, @data.deep_stringify_keys.merge('version' => 2).to_yaml
    end

    def respond_to_missing?(name, include_private = false)
      @data.respond_to?(name, include_private) || super
    end

    def method_missing(method, *args, &block)
      return @data.public_send(method, *args, &block) if @data.respond_to?(method, false)
      super
    end

    def deep_merge(**hash)
      @data = @data.deep_merge hash
    end

    private

      def name_from_file(file)
        file.to_s.gsub '.', '_'
      end
  end
end
