module Hajimari
  class << self
    def root
      Ekylibre::Tenant.private_directory.join('plugins', 'hajimari')
    end

    def manifest_file
      root.join('manifest.yml')
    end

    def after_login_path(resource)
      pref = Preference.get!('first_run.proposed', false, :boolean)
      return nil if pref.value.is_a?(TrueClass)
      return {controller: 'backend/hajimari/welcomes', action: :show}
    end

    def cap_import_file
      hajimari_imports_dir.join('cap_import_file.xml')
    end

    def cap_land_parcel_clusters_file
      hajimari_imports_dir.join('cap_land_parcel_clusters.json')
    end

    def cap_land_parcels_file
      hajimari_imports_dir.join('cap_land_parcels.json')
    end

    def cultivable_zones_file
      hajimari_imports_dir.join('cultivable_zones.json')
    end

    def buildings_file
      hajimari_imports_dir.join('buildings.json')
    end

    def storages_file
      hajimari_imports_dir.join('storages.json')
    end

    ### import directories definition ###
    def hajimari_imports_dir
      path = root.join('auto')
      FileUtils.mkdir_p root.join('auto') unless path.exist?
      path
    end

    def manual_imports_dir
      root.join('manual')
    end
  end
end
