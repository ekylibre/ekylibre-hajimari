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
    hash = {}
    hash[:equipments] = load_equipments.as_json.collect{ |k| k.except(:id)} || {}

    manifest = load_settings
    manifest.merge!(hash)

    File.write(Hajimari.manifest_file, manifest.to_yaml)
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def load_equipments
    equipments = []
    session[:equipments].each do |equipment|
      equipments << ::HajimariEquipment.new(equipment)
    end
    equipments
  end

  def compute
    @equipments = load_equipments

    unless params[:equipment].blank?
      equipment = ::HajimariEquipment.new(params[:equipment])
      if equipment.valid?
        @equipments << equipment
        session[:equipments] = @equipments.as_json
      end
    end

    respond_to do |format|
      format.js
    end
  end

  def delete
    @equipments = load_equipments

    unless params[:id].blank?
      @equipments = @equipments.reject{|k| k.id == params[:id]}
      session[:equipments] = @equipments.as_json
    end

    respond_to do |format|
      format.js { render 'compute' }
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


    zones = []

    Dir.glob(Hajimari.building_divisions_file) do |file|
      file = File.read(file)
      unless file.blank?
        zones << JSON.parse(file)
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
      zones.collect{ |b| b['features'].collect { |k| @zones << k['properties']['name'] } }.flatten
    end

    @equipments = []

    (manifest[:equipments] || []).each do |equipment|
      @equipments << ::HajimariEquipment.new(name: equipment[:name], type: equipment[:type], zone: equipment[:zone])
    end

    session.delete(:equipments)
    session[:equipments] = @equipments.as_json

    @types = [:baler, :tractor, :trailer, :truck, :wine_press].map{ |k| [Nomen::ProductNatureVariant[k].human_name, k] }

    return manifest
  end

end
