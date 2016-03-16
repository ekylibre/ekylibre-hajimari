module Hajimari
  class Import
    def self.find_or_initialize(relative_path, nature, options = {})
      new(relative_path, nature, options)
    end

    def self.dir
      Hajimari.imports_dir
    end

    attr_reader :name, :nature, :relative_path

    def initialize(relative_path, nature, options = {})
      # unless Nomen::ExchangeNature.find(nature)
      unless ActiveExchanger::Base.find(nature)
        puts "Unknown exchange nature: #{nature.inspect}".red
        Rails.logger.warn("Unknown exchange nature: #{nature.inspect}")
      end
      @relative_path = relative_path.gsub(/\_(json|csv|xml)$/, '.\1')
      @nature = nature
      @name = options[:name] || @relative_path.to_s.downcase.gsub(/\W+/, '_').to_sym
      @runnable = !options[:run].is_a?(FalseClass)
    end

    delegate :exist?, to: :path

    def path
      self.class.dir.join(relative_path)
    end

    def write(content)
      FileUtils.mkdir_p(path.dirname)
      File.write(path, content)
      if @runnable
        manifest = Hajimari.load_manifest
        manifest[:imports] ||= {}
        manifest[:imports][name] = {
          file: path.relative_path_from(self.class.dir).to_s,
          nature: nature.to_s
        }
        Hajimari.write_manifest(manifest)
      end
    end
    alias_method :data=, :write

    def destroy
      manifest = Hajimari.load_manifest
      manifest[:imports] ||= {}
      import = manifest[:imports].delete(name)
      FileUtils.rm_rf(path) if import
      Hajimari.write_manifest(manifest)
    end

    alias_method :remove, :destroy

    def read
      fail 'No file' unless exist?
      File.read(path)
    end

    # Try to read file as GeoJSON
    # Test is any feature present
    def read_geojson
      json = read_json
      if json && ::Charta::GeoJSON.valid?(json) && json['features'].any?
        return json
      end
      nil
    end

    def read_json
      if exist?
        content = read
        return JSON.parse(content) unless content.blank?
      end
      return nil
    rescue
      return nil
    end
  end
end
