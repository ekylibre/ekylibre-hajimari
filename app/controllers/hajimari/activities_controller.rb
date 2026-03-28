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

module Hajimari
  class ActivitiesController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def varieties
      types = {}
      types[:plant_farming] = :plant
      types[:animal_farming] = :animal

      activity_family = params[:activity] ? params[:activity][:family] : :vegetal

      type = types[activity_family.to_sym]

      non_root_varieties = Onoma::Variety.all(type).select { |v| v.count('_') == 1 }
      @varieties = non_root_varieties.map { |v| [Onoma::Variety[v].human_name, v] }.sort_by { |(name, _value)| name.parameterize }

      if params[:q].present?
        @varieties.select! { |human_name, _name| human_name =~ /#{params[:q]}/i }
      end

      if params['id'] == 'bos_taurus'
        @varieties = [[Onoma::Variety['bos_taurus'].human_name, 'bos_taurus']]
      end

      if params['id'] == 'equipment'
        @varieties = [[Onoma::Variety['equipment'].human_name, 'equipment']]
      end

      if params['id'] == 'service'
        @varieties = [[Onoma::Variety['service'].human_name, 'service']]
      end

      respond_to do |format|
        format.html { render partial: 'varieties', locals: { items: @varieties, query: params[:q] }}
        format.json { render json:  [{ id: @varieties.first.last, label:  @varieties.first.first }] }
      end
    end

    def edit
      manifest = load_manifest
      manifest[:company] ||= {}

      select_activity_families = Onoma::ActivityFamily.all.reject { |k| %i[plant_farming vine_farming].include? k.to_sym }
      sorting_references = Ekylibre::Application.config.sorting_reference['activity_families']
      activity_families = Onoma::ActivityFamily.all.sort_by{ |a| sorting_references.index(a) || Float::INFINITY }

      @families = activity_families.collect do |family|
        onoma_family = Onoma::ActivityFamily.find(family)
        [onoma_family.human_name, onoma_family.name]
      end

      @activities = manifest[:company][:activities] || []

      unless @activities.present? && @activities.all? { |a| a.is_a?(Hash) && a.key?(:name) && a.key?(:label_fr) }
        @activities = []
      end
    end

    def compute
      manifest = load_manifest
      manifest[:company] ||= {}

      @activities = manifest[:company][:activities] || []

      existing_activity = @activities.map{|v| v[:name]}.include?(params[:activity][:name])
      if existing_activity
        flash[:alert] = :uniq_activity_name.tl
      end

      unless params[:activity].blank? || params[:activity][:name].blank? ||
             params[:activity][:family].blank? || existing_activity.present?

        id = Time.now.to_i.to_s + Time.now.usec.to_s

        activity = params[:activity]
        activity[:id] = id
        activity[:label_fr] = activity[:name]
        activity[:production_reference_name] = activity[:production_reference_name]

        @activities.unshift(activity.permit!.to_h)
        manifest[:company][:activities] = @activities
        write_manifest(manifest)
      end

      respond_to do |format|
        format.js
      end
    end

    def destroy
      if params[:id].present?
        manifest = load_manifest
        manifest[:company] ||= {}
        @activities = manifest[:company][:activities] || []
        @activities.reject! { |k| k.key?(:id) && k[:id] == params[:id] }
        manifest[:company][:activities] = @activities
        write_manifest(manifest)
      end
      respond_to do |format|
        format.js { render 'compute' }
      end
    end
  end
end
