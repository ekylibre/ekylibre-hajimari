# TIPS: restart server on update
module HajimariHelper
  def step_breadcrumbs_tag
    ActiveSupport::Deprecation.warn 'Does nothing, breadcrumbs already in the layout!'
  end

  def delete_shape_modal
    render partial: 'shape_deletion_modal'
  end

  def map_editor_explanation_modal
    render partial: 'map_editor_explanation_modal'
  end

  def help_zone(n = nil)
    render partial: 'help_zone', locals: { notice: n }
  end

  def file_slice_tag(options = {})
    render partial: 'file_slice', locals: options
  end

  def information_panel
    render 'information_panel'
  end
end
