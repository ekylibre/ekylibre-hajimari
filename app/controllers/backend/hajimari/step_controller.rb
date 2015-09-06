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

class Backend::Hajimari::StepController < Backend::Hajimari::BaseController

  STEPS = [:global_settings, :activities, :cap_imports, :cap_land_parcel_clusters, :cap_land_parcels, :cultivable_zones, :zones, :building_divisions, :storages, :equipments, :file_imports, :validations]

  helper_method :next_step_path, :previous_step_path
  
  hide_action :get_steps
  def get_steps
    STEPS
  end

  protected

  def next_step_path
    step = controller_name.to_sym
    unless index = STEPS.find_index(step)
      raise "Unable to determine next step from #{step}"
    end
    following = STEPS[index + 1]
    {controller: following, action: :show}
  end

  def redirect_to_next_step
    redirect_to next_step_path
  end

  def previous_step_path
    step = controller_name.to_sym
    unless index = STEPS.find_index(step)
      raise "Unable to determine previous step from #{step}"
    end
    preceding = STEPS[index - 1]
    {Controller: preceding, action: :show}
  end

  def redirect_to_previous_step
    redirect_to previous_step_path
  end
  
end
