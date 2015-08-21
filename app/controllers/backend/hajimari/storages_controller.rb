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

class Backend::Hajimari::StoragesController < Backend::Hajimari::StepController
  include ::LeafletShapeImporter

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    manifest = load_settings
    # manifest[:storages] = {}

    # File.write(Hajimari.manifest_file, manifest.to_yaml)
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def upload
    file_parsed = false
    @import_geojson = {}

    if remotipart_submitted?
      uploaded = params[:import_file]
      unless uploaded.blank?
        format = params[:importer_format]
        geometries = import_shapes(uploaded, format)

        unless geometries.nil?
          # @import_geojson = ::Charta::Geometry.new(geometries,nil,format).transform(:WGS84).to_geojson.to_json
          @import_geojson = geometries.to_json
        end

        file_parsed = true unless @import_geojson.blank?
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
      begin
        File.write(Hajimari.storages_file, params['shape'].to_s)
        file_saved = true
      rescue
        file_saved = false
        #TODO: send parsing error
      end
    end

    respond_to do |format|
      if file_saved
        format.json { head :no_content }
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
    @storages = (manifest[:storages] || {}).deep_symbolize_keys

    reference_geojson = []

    Dir.glob(Hajimari.building_divisions_file) do |file|
      file = File.read(file)
      unless file.blank?
        reference_geojson << JSON.parse(file)
      end
    end

    if Hajimari.cap_land_parcels_file.exist?
      file = File.read(Hajimari.cap_land_parcels_file)
      unless file.blank?
        reference_geojson << JSON.parse(file)
      end
    end

    if reference_geojson
      #to reference layer
      @zones_geojson = reference_geojson.collect{|k| k['features']}.flatten

      #to dropdown
      @zones = reference_geojson.collect{ |b| b['features'].collect { |k| { internal_id: k['properties']['internal_id'], name: k['properties']['name'] || k['properties']['id'], level: k['properties']['level'] }.reject{ |_,v| v.blank? } } }.flatten
    end

    if Hajimari.zones_file.exist?
      file = File.read(Hajimari.zones_file)
      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        @cap_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil
      end
    end

    #load user-defined shapes
    @firstrun_geojson = nil
    if Hajimari.storages_file.exist?
      file = File.read(Hajimari.storages_file)
      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        @firstrun_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil
      end
    end

    #if user hasn't his own shapes.
    # if @firstrun_geojson.empty?
    #   @firstrun_geojson = @cap_geojson
    # end

    return manifest
  end

end
