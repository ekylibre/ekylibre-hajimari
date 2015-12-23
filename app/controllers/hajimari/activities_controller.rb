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

class Hajimari::ActivitiesController < Hajimari::StepController
  def show
    redirect_to action: :edit
  end

  def varieties
    types = {}
    types[:vegetal_crops] = :plant
    types[:animal_farming] = :animal

    activity_family = params[:activity] ? params[:activity][:family] : :vegetal

    type = types[activity_family.to_sym]

    @varieties = Nomen::Varieties.all(type).select { |v| v.count('_') == 1 }.collect { |v| [Nomen::Variety[v].human_name, v] }.sort { |a, b| a[0] <=> b[0] }

    render partial: 'varieties', locals: { items: @varieties, query: params[:q] }
  end

  def edit
    manifest = load_manifest
    manifest[:company] ||= {}

    @families = Nomen::ActivityFamily.roots.select { |k| [:vegetal_crops, :animal_farming].include? k.name.to_sym }.collect do |family|
      [family.human_name, family.name]
    end

    @activities = manifest[:company][:activities] || []

    # first load ? Fill with telepac and write manifest
    if @activities.blank?

      cap_activities = []
      telepac_file = TelepacFile.find_or_initialize
      cap_activities = telepac_file.activities if telepac_file.exist?

      @activities = cap_activities
      manifest[:company][:activities] = @activities
      manifest[:preferences][:create_activities_from_telepac] = true
      write_manifest(manifest)
    end
  end

  def compute
    unless params[:activity].blank? || params[:activity][:name].blank? || params[:activity][:family].blank? || params[:activity][:variety].blank?

      manifest = load_manifest
      manifest[:company] ||= {}

      @activities = manifest[:company][:activities] || []

      id = Time.now.to_i.to_s + Time.now.usec.to_s

      activity = params[:activity]
      activity[:id] = id
      activity[:label_fr] = params[:activity][:name]

      @activities << activity
      manifest[:company][:activities] = @activities

      write_manifest(manifest)

    end

    respond_to do |format|
      format.js
    end
  end

  def destroy
    unless params[:id].blank?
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

  def report
    manifest = load_manifest
    manifest[:company] ||= {}
    activities = manifest[:company][:activities]

    # only added activities
    activities.select! { |a| a.has_key?(:id) }

    csv_string = CSV.generate do |csv|
      csv << ['name', 'family' ,'variety']
      activities.collect do |a|
        [a[:name], a[:family], a[:variety]]
      end.each do |row|
        csv << row
      end
    end

    import = find_import(:ekylibre_activities)
    import.data = csv_string

    (activities.is_a?(Array) && activities.any?) ? :ok : :missing
  end
end
