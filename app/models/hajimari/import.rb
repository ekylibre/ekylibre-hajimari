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
      exchanger = begin
                    ActiveExchanger::Base.find(nature)
                  rescue StandardError
                    nil
                  end
      Rails.logger.warn("Unknown exchange nature: #{nature.inspect}") unless exchanger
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
      update_manifest
    end

    def create_file
      FileUtils.mkdir_p(path.dirname)
      FileUtils.touch(path)
    end

    def data=(content)
      text_warn = 'For semantic purposes: hides the fact that data= actually WRITES data to disk. Use Import::write() instead.'
      Ekylibre.deprecator.warn(text_warn)
      write content
    end

    def update_manifest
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

    def destroy
      manifest = Hajimari.load_manifest
      manifest[:imports] ||= {}
      import = manifest[:imports].delete(name)
      FileUtils.rm_rf(path) if import
      Hajimari.write_manifest(manifest)
    end

    alias remove destroy

    def read
      raise 'No file' unless exist?

      File.read(path)
    end

    # Try to read file as GeoJSON
    # Test is any feature present
    def read_geojson
      json = read_json
      if json && ::Geo::GeoJSON.valid?(json) && json['features'].any?
        return json
      end

      nil
    end

    def read_json
      if exist?
        content = read
        return JSON.parse(content) if content.present?
      end
      return nil
    rescue
      return nil
    end
  end
end
