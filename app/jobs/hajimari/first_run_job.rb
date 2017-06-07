module Hajimari
  class FirstRunJob < ActiveJob::Base
    queue_as :critical

    def perform(path)
      folder = Ekylibre::FirstRun::Folder.new(path)
      folder.run
      User.notify_administrators(:all_data_import_finished, {}, level: :success)
    end
  end
end
