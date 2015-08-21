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

class Backend::Hajimari::BuildingDivisionsController < Backend::Hajimari::StepController
  include ::LeafletShapeImporter

  def zones_steps
    if Hajimari.zones_file.exist?
      file = File.read(Hajimari.zones_file)
      unless file.blank?
        zones_geojson = JSON.parse(file)
        return zones_geojson['features'].collect{ |k| k['properties']['name'] }
      end
    end
  end

  def redirect_to_next_zone(zone)
    index = zones_steps.find_index(zone)
    if index + 1 > (zones_steps.length - 1)
      redirect_to_next_step
    else
      zone = zones_steps.at(index + 1)
      redirect_to action: :edit, current_zone: zone
     end
  end

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings params['current_zone']
  end

  def update
    # manifest = load_settings
    # manifest[:zones] = {
    #     min_level: params[:min_level],
    #     max_level: params[:max_level]
    # }
    #
    # File.write(Hajimari.manifest_file, manifest.to_yaml)
    # redirect_to_next_step
    redirect_to_next_zone params[:current_zone]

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

    unless params[:shape].blank? or params[:attributes][:current_zone].blank? or not zones_steps.find_index(params[:attributes][:current_zone])
      begin
        File.write(Hajimari.building_divisions_file(params[:attributes][:current_zone]), params[:shape].to_s)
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

  def load_settings(zone = nil)
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file)
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end
    @zones = (manifest[:zones] || {}).deep_symbolize_keys

    if Hajimari.zones_file.exist?
      file = File.read(Hajimari.zones_file)

      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        zones_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil

        if zone.nil?
          zone = zones_steps[0] unless zones_steps.empty?
        end

      end

      if zone and zones_steps.find_index(zone)
        zones_geojson['features'].reject! { |k| k['properties']['name'] != zone }
      end

      @zones_geojson = zones_geojson

      @zones[:current_zone] = zone

      building_divisions_file =  Hajimari.building_divisions_file zone

      #load user-defined shapes
      @firstrun_geojson = nil
      if building_divisions_file.exist?
        file = File.read(building_divisions_file)
        if not file.blank? and ::Charta::GeoJSON.valid?(file)
          @firstrun_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil
        end
      end

      @cap_geojson = @firstrun_geojson
    end

      #if user hasn't his own shapes.
    # if @firstrun_geojson.empty?
    #   @firstrun_geojson = @cap_geojson
    # end

    return manifest
  end

end
