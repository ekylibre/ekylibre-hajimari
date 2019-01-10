module Hajimari
  class FirstRunJob < ActiveJob::Base
    queue_as :critical

    TIMEOUT = 3000

    def perform(path)
      generate_imports_folder
      tenant = Ekylibre::Tenant.current
      @threads = {}
      @threads[:import] = Thread.new { Ekylibre::Tenant.switch(tenant) { import(path) } }
      @threads[:monitor] = Thread.new { Ekylibre::Tenant.switch(tenant) { monitor } }
      @threads.values.each(&:join)
    ensure
      @threads.values.each(&:terminate)
    end

    private

    def import(path)
      folder = Ekylibre::FirstRun::Folder.new(path)
      begin
        folder.run
      rescue RuntimeError => e
        Rails.logger.error $!
        Rails.logger.error $!.backtrace.join("\n")
        ExceptionNotifier.notify_exception($!, { data: { message: e }, email_prefix: '[First-Run Error]' })
        path = Ekylibre::Tenant.private_directory.join('tmp', 'imports', 'first_run.errors')
        FileUtils.mkdir_p(path.dirname)
        File.write(path, "#{e.class} : #{e.message}")
        @threads[:monitor].exit
        raise e
      end
      User.notify_administrators(:all_data_import_finished, {}, level: :success)
      @threads[:monitor].exit
    end

    def monitor
      value = 0
      stop = false
      path = Ekylibre::Tenant.private_directory.join('tmp', 'imports', 'first_run.monitor')
      File.write(path, "#{Time.now}, #{value}; ")
      loop do
        progress ||= Progress.fetch('first_run')
        next if progress.nil?
        old_value = value
        break if old_value.nonzero? && value.zero?
        break if stop

        value = progress.value
        time = Time.now
        if value != old_value
          changed_at = time
          FileUtils.mkdir_p(path.dirname)
          open(path, 'a') do |f|
            f << "#{time}, #{value}; "
          end
        end
        if time - (changed_at || time) > TIMEOUT
          generate_file_error
          file = File.open(path)
          SupportMailers.first_run_errors(file, time).deliver_now
          stop = true
        end
        sleep 1
      end
    end

    def generate_file_error
      path = Ekylibre::Tenant.private_directory.join('tmp', 'imports', 'first_run.errors')
      FileUtils.mkdir_p(path.dirname)
      File.write(path, 'generation_of_import_is_to_long')
    end

    def generate_imports_folder
      path = Ekylibre::Tenant.private_directory.join('tmp', 'imports')
      FileUtils.mkdir_p(path)
    end
  end
end
