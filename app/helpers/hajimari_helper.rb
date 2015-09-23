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

  def file_slice_tag(options = {})
    render partial: 'file_slice', locals: options
  end
end
