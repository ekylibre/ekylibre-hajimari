module Backend
  BaseController.before_action :first_run_or_backend
  BaseController.hide_action :first_run_or_backend
  BaseController.send(:define_method, :first_run_or_backend) do
    unless(Preference.get('first_run.executed').value || params[:controller].include?('hajimari') || session[:allow_access_backend])
      redirect_to hajimari_path
    end
  end
end
