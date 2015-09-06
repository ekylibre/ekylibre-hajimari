# coding: utf-8
#TIPS: restart server on update
module Backend::Hajimari::HajimariHelper
  def step_breadcrumbs_tag
    all_steps = controller.get_steps
    current_step = controller_name.to_sym

    current_index = all_steps.find_index(current_step)
    content_for(:before_title) do
      content_tag(:div, class:'container-fluid') do
        content_tag(:div, class: 'row step-breadcrumbs') do
          html = ''
          for step in all_steps do
            html += content_tag(:div, class: "col-xs-1 step-breadcrumbs-step #{((step.equal? current_step) ? 'active': (all_steps.find_index(step) < current_index) ? 'complete': 'disabled')}") do
              content_tag(:div, step.tl, class: 'text-center step-breadcrumbs-stepnum') +
              content_tag(:div, content_tag(:div, '', class: 'progress-bar'), class: 'progress') +
              link_to('', {controller: step, action: :show}, class: 'step-breadcrumbs-dot')
            end
          end
          html.html_safe
        end
      end
    end
  end

  def delete_shape_modal
    modal(:delete_shape) do
      content_tag(:div, class:'modal-body') do
        content_tag(:div, class:'row') do
          content_tag(:div, content_tag(:p, :confirm_sentence.tl), class:'col-md-12')
        end
      end.html_safe +
      content_tag(:div, class:'modal-footer') do
        link_to(:destroy.ta, '#', data: {action: 'delete'}, class: "btn btn-default")
      end.html_safe
    end
  end

  def file_slice_tag(options = {})
    import = options

    internal_id = import.keys.first
    file = import[internal_id].delete(:file)
    nature = import[internal_id].delete(:nature)
    html = ''

    html += content_tag(:div, {class: 'file-slice'}) do
      content_tag(:div, class: 'actions') do
        link_to('', { action: 'delete', id: internal_id }, method: :delete, remote: true, data: {action: 'delete'})
      end +
        content_tag(:div, file, class: 'file-name') +
        content_tag(:div, nature, class: 'file-type')
    end
    html.html_safe
  end
end
