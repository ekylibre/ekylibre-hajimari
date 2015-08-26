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

class Backend::Hajimari::FileImportsController < Backend::Hajimari::StepController

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def delete
    file_delete = false
    unless params[:name].blank? or params[:type].blank?
      file = Hajimari.imports_file(params[:name], params[:type])
      File.delete(file) if file.exist?
      file_delete = true
    end
    respond_to do |format|
      if file_delete
        format.json { head :no_content }
      else
        format.json { render json: {error: 'Failed to delete'}, status: 500 }
      end
    end
  end

  def upload
    file_upload = false
    @import_file = {}

    if remotipart_submitted?
      uploaded = params[:file]
      type = params[:type]

      unless uploaded.blank? or type.blank?
        filename = Hajimari.imports_file(uploaded.original_filename, type)
        File.write(filename, uploaded.read)

        @import_file[:name] = uploaded.original_filename
        @import_file[:type] = type
        file_upload = true
      end

    end
    respond_to do |format|
      if remotipart_submitted? and file_upload
        format.js
      else
        format.html
      end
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

    @types = []
    Nomen::ExchangeNature.list.each do |item|
      @types << [item.human_name, item.name]
    end

    @files = []
    Dir.glob(Hajimari.imports_file) do |file|
        @files << { name: file.slice(/import\$(.*)\$(.*)/,2), type: file.slice(/import\$(.*)\$(.*)/,1) }
    end

    return manifest
  end

end
