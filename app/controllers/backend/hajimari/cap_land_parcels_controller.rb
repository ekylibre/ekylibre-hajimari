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

class Backend::Hajimari::CapLandParcelsController < Backend::Hajimari::StepController

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def compute
    file_saved = false

    unless params['shape'].blank?
      begin
        File.write(Hajimari.cap_land_parcels_file, params['shape'].to_s)
        file_saved = true
      rescue
        file_saved = false
        #TODO: send parsing error
      end
    end

    respond_to do |format|
      if file_saved
        format.json { render json: {status: 'OK'}, status: 201 }
      else
        format.json { render json: {error: 'Failed to save'}, status: 500 }
      end
    end
  end

  protected

  def load_settings
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end

    #load user-defined shapes
    @clusters_geojson = {}
    if Hajimari.cap_land_parcel_clusters_file.exist?
      file = File.read(Hajimari.cap_land_parcel_clusters_file)
      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        @clusters_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil
      end
    end

    #load cap shapes
    if Hajimari.cap_import_file.exist?
      cap_import = CapImport.new({file: Hajimari.cap_import_file})

      cap_import.shapes({of: [:land_parcels]})
      cap_geojson = cap_import.as_geojson
    end

    #load user-defined shapes
    @firstrun_geojson = {}
    if Hajimari.cap_land_parcels_file.exist?
      file = File.read(Hajimari.cap_land_parcels_file)
      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        @firstrun_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : {}
      end
    end

    #if user hasn't his own shapes.
    if @firstrun_geojson.empty?
      @firstrun_geojson = cap_geojson unless cap_geojson.nil?
    end

    return manifest
  end

end
