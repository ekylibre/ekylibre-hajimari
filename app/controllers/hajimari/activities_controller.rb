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

  def edit
    manifest = load_manifest
    manifest[:company] ||= {}
    @activities = manifest[:company][:activities] || {}
  end

  def update
    families = params[:activities].select { |_k, v| v[:selected].to_i > 0 }.keys
    manifest = load_manifest
    manifest[:company] ||= {}
    manifest[:company][:activities] = families.map(&:to_s)
    write_manifest(manifest)

    #Add variants matching to activities
    variants = {}

    f = YAML.load_file(Hajimari.variants_file).deep_symbolize_keys
    families.each do |family|

      variants[family.to_sym] = f[family.to_sym] || {}
    end

    import = find_import(:ekylibre_variants_json)
    import.data = variants.compact.to_json


    redirect_to_next_step
  end

  def report
    manifest = load_manifest
    manifest[:company] ||= {}
    activities = manifest[:company][:activities]
    (activities.is_a?(Array) && activities.any?) ? :ok : :missing
  end
end
