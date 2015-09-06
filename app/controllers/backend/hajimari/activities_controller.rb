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

class Backend::Hajimari::ActivitiesController < Backend::Hajimari::StepController


  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    families = params[:activities].select{|k,v| v[:selected].to_i > 0}.keys
    manifest = load_settings
    manifest[:activities] = families.inject({}) do |h, a|
      h[a] = {}
      h
    end
    File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  protected

  def load_settings
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end
    @activities = (manifest["activities"] || {}).deep_symbolize_keys
    return manifest
  end

end
