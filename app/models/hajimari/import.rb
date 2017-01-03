module Hajimari
  class Import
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

    def initialize(relative_path: '', nature: '', options: {})
      @id = SecureRandom.uuid
      @nature = nature
      @relative_path = relative_path.gsub(/\_(json|csv|xml)$/, '.\1')
      @name = options[:name] || @relative_path.to_s.downcase.gsub(/\W+/, '_').to_sym
      @runnable = !options[:run].is_a?(FalseClass)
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







    # def self.find_or_initialize(relative_path, nature, options = {})
    #   new(relative_path, nature, options)
    # end

    def self.dir
     Hajimari.imports_dir
    end

    attr_reader :name, :nature, :relative_path

    # def initialize(relative_path, nature, options = {})
    #   unless ActiveExchanger::Base.find(nature)
    #     puts "Unknown exchanger: #{nature.inspect}".red
    #     Rails.logger.warn("Unknown exchange nature: #{nature.inspect}")
    #   end
    #   @relative_path = relative_path.gsub(/\_(json|csv|xml)$/, '.\1')
    #   @nature = nature
    #   @name = options[:name] || @relative_path.to_s.downcase.gsub(/\W+/, '_').to_sym
    #   @runnable = !options[:run].is_a?(FalseClass)
    # end

    # delegate :exist?, to: :path

    def path
      self.class.dir.join(relative_path)
    end

    def exist?
      self.import.exists?
    end

    def write(content)
      FileUtils.mkdir_p(path.dirname)
      File.write(path, content)
      update_manifest
    end
    alias data= write

    def update_manifest
      if @runnable
        manifest = Hajimari.load_manifest
        manifest[:imports] ||= {}
	byebug
        manifest[:imports][name] = {
	  file: self.import.instance.path.relative_path_from(self.class.dir).to_s,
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
