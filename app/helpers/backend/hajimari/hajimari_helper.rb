module Backend::Hajimari::HajimariHelper
  def step_breadcrumbs_tag
    #TODO plugin helper doesn't work. + render using content_tag
    content_for(:before_title, render(partial:'layouts/step_breadcrumbs', locals: {current_step: controller_name().to_sym, all_steps: get_steps}))
  end
end