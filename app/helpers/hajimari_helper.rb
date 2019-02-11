# TIPS: restart server on update
module HajimariHelper
  # Show steps in before_title content place
  def step_breadcrumbs_tag
    content_for(:before_title) do
      render partial: 'breadcrumbs'
    end
  end

  def delete_shape_modal
    render partial: 'shape_deletion_modal'
  end

  def map_editor_explanation_modal
    render partial: 'map_editor_explanation_modal'
  end

  def help_zone(n = nil, map_present = true)
    content_for(:help_zone) do
      render partial: 'help_zone', locals: { notice: n, map_present: map_present }
    end
  end

  def file_slice_tag(options = {})
    render partial: 'file_slice', locals: options
  end

  def information_panel
    render 'information_panel'
  end
end
