class Hajimari::FirstRunJob < ActiveJob::Base
  queue_as :default

  def perform(path)
    folder = Ekylibre::FirstRun::Folder.new(path)
    folder.run
    User.notify_administrators(:all_data_import_finished, {}, level: :success)
  end
end
