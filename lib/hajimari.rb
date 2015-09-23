module Hajimari
  class << self
    def root
      Ekylibre::Tenant.private_directory.join('plugins', 'hajimari')
    end

    def manifest_file
      root.join('manifest.yml')
    end

    def proposed_preference
      Preference.get!('first_run.proposed', false, :boolean)
    end

    def after_login_path(_resource)
      pref = proposed_preference
      return nil if pref.value.is_a?(TrueClass)
      { controller: :hajimari, action: :show }
    end

    def imports_dir
      root.join('imports')
    end

    def load_manifest
      manifest = {}
      if Hajimari.manifest_file.exist?
        manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
      else
        FileUtils.mkdir_p Hajimari.manifest_file.dirname
      end
      manifest
    end

    def write_manifest(hash = {})
      File.write(Hajimari.manifest_file, hash.deep_stringify_keys.to_yaml)
    end
  end
end
