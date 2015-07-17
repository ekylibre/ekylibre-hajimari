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

  def compute
    land_parcels_clusters_filename = 'land_parcels_clusters.json'

    file_saved = false

    unless params['shape'].blank?
      File.write(Hajimari.root.join(land_parcels_clusters_filename),params['shape'].to_s)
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
    @cap_land_parcel_clusters = (manifest["cap_land_parcel_clusters"] || {}).deep_symbolize_keys

    land_parcels_clusters_filename = 'land_parcels_clusters.json'
    @saved_geojson = {}
    if Hajimari.root.join(land_parcels_clusters_filename).exist?
      file = File.read(Hajimari.root.join(land_parcels_clusters_filename))
      unless file.blank?
        @saved_geojson = JSON.parse(file)
      end
    end

    return manifest
  end

end
