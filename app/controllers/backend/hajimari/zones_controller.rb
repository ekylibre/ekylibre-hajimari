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

class Backend::Hajimari::ZonesController < Backend::Hajimari::StepController

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    manifest = load_settings
    manifest[:zones] = {
        min_level: params[:min_level],
        max_level: params[:max_level]
    }

    File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def compute
    file_saved = false

    unless params['shape'].blank?
      begin
        File.write(Hajimari.buildings_file, params['shape'].to_s)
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
    @zones = (manifest[:zones] || {}).deep_symbolize_keys

    #load user-defined shapes
    @firstrun_geojson = nil
    if Hajimari.buildings_file.exist?
      file = File.read(Hajimari.buildings_file)
      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        @firstrun_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil
      end
    end

    @cultivable_zones_geojson = {}
    if Hajimari.cultivable_zones_file.exist?
      file = File.read(Hajimari.cultivable_zones_file)
      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        @cultivable_zones_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil
      end
    end

    return manifest
  end

end
