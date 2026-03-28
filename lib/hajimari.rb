# frozen_string_literal: true

require_relative 'hajimari/version'
require_relative 'hajimari/manifest'
require_relative 'hajimari/saassy'
require_relative 'hajimari/ekyviti'
require_relative 'hajimari/ekyagri'
require_relative 'hajimari/engine' if defined?(::Rails)

module Hajimari
  TELEPAC_FILE_NAME = 'telepac_cap_statement.xml'

  class << self
    def root
      if Rails.env == 'test'
        Engine.root.join('test', 'fixtures')
      else
        Ekylibre::Tenant.private_directory.join('plugins', 'hajimari')
      end
    end

    def manifest_file
      Manifest.manifest_file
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

    # Allow user to edit and rerun first run : remove tmp files (progress + errors) and destroy current step
    def reset_after_support
      error_file_path = Ekylibre::Tenant.private_directory.join('tmp', 'imports', 'first_run.errors')
      FileUtils.rm_rf(error_file_path)
      progress = Progress.fetch('first_run')
      progress_file = progress.progress_file
      FileUtils.rm_rf(progress_file)
      Preference.destroy current_step_preference.id
    end

    def after_login_path(_resource)
      return nil if proposed_preference.value || executed_preference.value

      { controller: '/hajimari', action: :show }
    end

    def imports_dir
      root.join('imports')
    end

    def abaci_dir
      Hajimari::Engine.root.join('abaci')
    end

    def defaults_catalog_dir
      Hajimari::Engine.root.join('defaults')
    end

    def load_manifest
      ActiveSupport::Deprecation.warn('Use Manifest::load')
      Hajimari::Manifest.load.data
    end

    def write_manifest(hash = {})
      ActiveSupport::Deprecation.warn('Use Manifest::write')
      manifest = Hajimari::Manifest.load
      manifest.data = hash
      manifest.write
    end

    # Load manifest in write mode
    def open_manifest
      raise 'Need block' unless block_given?

      Hajimari::Manifest.open do |m|
        yield m.data
      end
    end

    def read_telepac_import
      file_name = Hajimari.imports_dir.join Hajimari::TELEPAC_FILE_NAME

      File.read file_name if File.exist? file_name
    end

    def write_telepac_import(data)
      FileUtils.mkdir_p Hajimari.imports_dir

      File.write(Hajimari.imports_dir.join(Hajimari::TELEPAC_FILE_NAME), data)
    end

    def delete_telepac_file
      path = Hajimari.imports_dir.join Hajimari::TELEPAC_FILE_NAME

      FileUtils.rm_rf(path) if path.exist?
    end
  end
end
