require "hajimari/engine"

module Hajimari
  class << self
    def root
      Ekylibre::Tenant.private_directory.join('plugins', 'hajimari')
    end

    def manifest_file
      root.join('manifest.yml')
    end

    def proposed_preference
      Preference.get('first_run.assistant.proposed', false, :boolean)
    end

    def executed_preference
      Preference.get('first_run.executed', false, :boolean)
    end

    def current_step_preference
      Preference.get('first_run.assistant.current_step', 'none')
    end

    def reset
      Preference.destroy current_step_preference.id
      FileUtils.rm_rf Hajimari.root
    end

    def after_login_path(_resource)
      return nil if proposed_preference.value || executed_preference.value
      { controller: '/hajimari/application', action: :show }
    end

    def imports_dir
      Rails.root.join('private', Ekylibre::Tenant.current, "plugins", "hajimari", "imports")
    end

    def abaci_dir
      Hajimari::Engine.root.join('abaci')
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
      File.write(Hajimari.manifest_file, hash.deep_stringify_keys.merge('version' => 2).to_yaml)
    end

    # Load manifest in write mode
    def open_manifest
      raise 'Need block' unless block_given?
      manifest = load_manifest
      yield manifest
      write_manifest manifest
    end
  end
end
