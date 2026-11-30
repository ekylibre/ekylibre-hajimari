module Hajimari
  class FirstRunJob < ApplicationJob
    queue_as :critical

    def perform(path)
      # ApplicationJob switches to the tenant of the enqueuing request
      generate_imports_folder
      import(path)
    end

    private

      def import(path)
        folder = Ekylibre::FirstRun::Folder.new(path)
        begin
          folder.run

          User.notify_administrators(:all_data_import_finished, {}, level: :success)
        rescue StandardError => e
          Rails.logger.error e
          Rails.logger.error e.backtrace.join("\n")
          if defined?(ExceptionNotifier)
            ExceptionNotifier.notify_exception(e, data: { message: e }, email_prefix: "[First-Run Error] #{Ekylibre::Tenant.current} ")
          end
          write_error_file(e)

          raise e
        end
      end

      # @param [StandardError] error
      def write_error_file(error)
        path = Ekylibre::Tenant.private_directory.join('tmp', 'imports', 'first_run.errors')
        File.write(path, "#{error.class} : #{error.message}")
      end

      def generate_imports_folder
        path = Ekylibre::Tenant.private_directory.join('tmp', 'imports')
        FileUtils.mkdir_p(path)
      end
  end
end
