module Hajimari

  class << self

    def root
      Ekylibre::Tenant.private_directory.join("plugins", "hajimari")
    end

    def manifest_file
      root.join('manifest.yml')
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
      path = root.join('imports', 'hajimari')
      FileUtils.mkdir_p root.join('imports', 'hajimari') unless path.exist?
      path
    end

    def manual_imports_dir
      root.join('imports', 'manual')
    end

  end

end
