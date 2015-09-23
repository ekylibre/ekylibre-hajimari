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

class Hajimari::ValidationsController < Hajimari::StepController
  def show
    @report = effective_steps.each_with_object({}) do |step, hash|
      hash[step] = "hajimari/#{step}_controller".camelize.constantize.new.report
      hash
    end
  end

  def run
    Hajimari::FirstRunJob.perform_later(Hajimari.root.to_s)
    notify_success :your_data_are_being_imported
    redirect_to backend_root_url
  end

  def destroy
    FileUtils.rm_rf Hajimari.root
    redirect_to controller: '/hajimari', action: :show
  end
end
