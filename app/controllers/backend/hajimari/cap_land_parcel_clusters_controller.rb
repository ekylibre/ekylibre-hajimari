# encoding: utf-8
# == License
# Ekylibre - Simple agricultural ERP
# Copyright (C) 2015 Brice Texier
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

class Backend::Hajimari::CapLandParcelClustersController < Backend::Hajimari::StepController


  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    # families = params[:cap_land_parcel_clusters].select{|k,v| v[:selected].to_i > 0}.keys
    # manifest = load_settings
    # manifest[:cap_land_parcel_clusters] = families.inject({}) do |h, a|
    #   h[a] = {}
    #   h
    # end
    # File.write(Hajimari.manifest_file, manifest.to_yaml)
    redirect_to_next_step
  end

  def upload
    file_parsed = false
    @import_geojson = {}
    geometries = nil

    if remotipart_submitted?
      uploaded = params[:import_file]
      unless uploaded.blank?
        format = params[:importer_format]
        #TODO: refactor import models and use an import dispatcher
        case format
          when "gml"
            # TODO: check if valid, delete file
            import = GmlImport.new({file: Hajimari.gml_import_file})
            import.save uploaded.read

            if import.valid?
              import.shapes
              geometries = import.as_wrapped_gml
            end
          when "kml"
            import = KmlImport.new({file: Hajimari.kml_import_file})
            import.save uploaded.read

            if import.valid?
              import.shapes
              geometries = import.as_wrapped_kml
            end
          when "geojson"
            # TODO: delete file
            import = GeojsonImport.new({file: Hajimari.geojson_import_file})
            import.save uploaded.read

            if import.valid?
              geometries = import.shapes({to: :json})
            end
        end

        unless geometries.nil?
          @import_geojson = ::Charta::Geometry.new(geometries,nil,format).transform(:WGS84).to_geojson.to_json
        end

        unless @import_geojson.blank?
          file_parsed = true
        end


      end
    end
    respond_to do |format|
      if remotipart_submitted? and file_parsed
        format.js
      else
        format.html
      end
    end
  end

  def compute
    file_saved = false

    unless params['shape'].blank?
      File.write(Hajimari.land_parcel_clusters_file,params['shape'].to_s)
      file_saved = true
    end

    respond_to do |format|
      if file_saved
        format.json  { head :no_content }
      else
        format.json { render json: {error: 'Failed to save'}, status: 500 }
      end
    end
  end

  protected

  def load_settings
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file)
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end
    # @cap_land_parcel_clusters = (manifest["cap_land_parcel_clusters"] || {}).deep_symbolize_keys

    #load cap shapes
    cap_import = CapImport.new({file: Hajimari.cap_import_file})

    cap_import.shapes({of: [:land_parcel_clusters], only: [:geometries]})
    # cap_import.shapes({of: [:land_parcels], only: [:geometries]})
    geometries = cap_import.as_wrapped_gml
    @cap_geojson = ::Charta::Geometry.new(geometries, nil, 'gml').transform(:WGS84).to_geojson.to_json


    #load user-defined shapes
    @firstrun_geojson = {}
    if Hajimari.land_parcel_clusters_file.exist?
      file = File.read(Hajimari.land_parcel_clusters_file)
      unless file.blank?
        @firstrun_geojson = JSON.parse(file)

      end
    end

    #if user hasn't his own shapes.
    if @firstrun_geojson.empty?
      @firstrun_geojson = @cap_geojson
    end

    return manifest
  end

end
