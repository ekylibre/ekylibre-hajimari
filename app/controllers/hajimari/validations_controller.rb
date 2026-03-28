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
  class ValidationsController < Hajimari::StepController
    def show
      @manifest = Hajimari::Manifest.load
    end

    def run
      if Hajimari::Saassy.ekyviti?
        Hajimari::Ekyviti.override_manifest
      else
        Hajimari::Ekyagri.override_manifest
      end

      Hajimari::FirstRunJob.perform_later(Hajimari.root.to_s)
      redirect_to controller: 'configurations', action: :show
    end

    def destroy
      Hajimari.reset
      redirect_to controller: '/hajimari', action: :show
    end
  end
end
