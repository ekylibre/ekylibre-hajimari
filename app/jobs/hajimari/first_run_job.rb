class Hajimari::FirstRunJob < Ekylibre::Job::Base
  queue_as :default

  def perform(path)
    Ekylibre::FirstRun.launch(path: path, mode: :hard, force: true)
  end
end
