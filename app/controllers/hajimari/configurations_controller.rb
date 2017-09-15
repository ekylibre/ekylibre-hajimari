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
  class ConfigurationsController < Hajimari::StepController
    def show
      @value = fetch_progress_value
    end

    def run_progress
      path = Ekylibre::Tenant.private_directory.join('tmp', 'imports', 'first_run.errors')
      if File.exist?(path)
        render partial: 'import_errors'
        FileUtils.rm_rf path
      else
        value = fetch_progress_value
        render partial: 'progress', locals: { value: value.round }
      end
    end

    protected

    def fetch_progress_value
      @progress = Progress.fetch('first_run')
      if @progress
        @progress.value
      elsif Preference.get('first_run.executed').value || false
        100
      else
        0
      end
    end
  end
end
