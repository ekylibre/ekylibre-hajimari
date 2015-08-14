module LeafletShapeImporter
  extend ActiveSupport::Concern

  module ClassMethods

    def import_shapes(file, format)
      geometries = nil
      #TODO: refactor import models and use an import dispatcher
      case format
        when "gml"
          # TODO: check if valid, delete file
          import = GmlImport.new({file: Hajimari.gml_import_file})
          import.save file.read

          if import.valid?
            import.shapes
            geometries = import.as_geojson
          end
        when "kml"
          import = KmlImport.new({file: Hajimari.kml_import_file})
          import.save file.read

          if import.valid?
            import.shapes
            geometries = import.as_wrapped_kml
          end
        when "geojson"
          # TODO: delete file
          import = GeojsonImport.new({file: Hajimari.geojson_import_file})
          import.save file.read

          if import.valid?
            geometries = import.shapes({to: :json})
          end
      end
      geometries
    end

  end

end