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

class Backend::Hajimari::GlobalSettingsController < Backend::Hajimari::StepController


  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    manifest = load_settings
    manifest.merge!(params[:manifest])
    File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)
    redirect_to_next_step
  end

  protected

  def load_settings
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end
    @settings = {}
    [:country, :language].each do |preference_name|
      @settings[preference_name] = manifest[preference_name.to_s]
    end
    # Enhance with browser detection
    @settings[:country]  ||= "fr"
    @settings[:language] ||= "fra"
    return manifest
  end

end
