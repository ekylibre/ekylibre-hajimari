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

class Backend::Hajimari::EquipmentsController < Backend::Hajimari::StepController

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
    manifest = load_settings

    unless params[:equipment].blank?
      equipment = ::HajimariEquipment.new(params[:equipment])
      if equipment.valid?
        @equipments << equipment

        hash = {}
        hash[:equipments] = @equipments.as_json || {}

        manifest.merge!(hash)

        File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)
      end
    end

    respond_to do |format|
      format.js
    end
  end

  def delete
    manifest = load_settings

    unless params[:id].blank?
      @equipments = @equipments.reject{|k| k.id == params[:id]}

      hash = {}
      hash[:equipments] = @equipments.as_json || {}

      manifest.merge!(hash)

      File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)
    end

    respond_to do |format|
      format.js { render 'compute' }
    end
  end

  protected

  # Load equipments from session
  def load_equipments
    equipments = []

    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys

      equipments = (manifest[:equipments] || []).collect do |equipment|
        ::HajimariEquipment.new(id: equipment[:id], name: equipment[:name], type: equipment[:type], zone: (@zones.include? equipment[:zone]) ? equipment[:zone] : '')
      end
    end
    equipments
  end

  def load_settings
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end

    zones = []


    if Hajimari.buildings_file.exist?
      file = File.read(Hajimari.buildings_file)

      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        zones_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : {}

        building_divisions = zones_geojson.fetch('features',{}).collect{ |k| k['properties']['divisions'] }

        if not building_divisions.length == 0 and ::Charta::GeoJSON.valid?(building_divisions.first)
          zones << building_divisions
          zones.flatten!
        end
      end
    end

    if Hajimari.cultivable_zones_file.exist?
      file = File.read(Hajimari.cultivable_zones_file)
      unless file.blank?
        zones << JSON.parse(file)
      end
    end

    @zones = []
    if zones
      @zones = zones.collect{ |b| b['features'].collect { |k| k['properties']['name'] } }.flatten
    end

    @equipments = load_equipments

    # give equipment from nomenclature of variant = Nomen::ProductNatureVariant
    @types = [:tractor, :implanter, :sower, :plow, :superficial_plow, :hoe, :spreader , :sprayer, :baler, :mower, :forager, :reaper, :trailer, :spreader_trailer, :silage_distributor].map{ |k| [Nomen::ProductNatureVariant[k].human_name, k] }

    return manifest
  end

end
