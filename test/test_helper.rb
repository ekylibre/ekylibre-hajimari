# Loaded after the test helper of the core (tests run from the core:
# `ruby -Itest` with the core test helper first)
require_relative '../lib/hajimari'

module Hajimari
  # The models of the wizard read and write the files of test/fixtures (root
  # of Hajimari in test): their content is saved before each test and
  # restored after, files created by the test are removed
  module FixtureFilesRestoration
    extend ActiveSupport::Concern

    included do
      setup do
        @saved_fixture_files = Dir[Hajimari.root.join('**', '*')].select { |path| File.file?(path) }
                                                                 .to_h { |path| [path, File.binread(path)] }
      end

      teardown do
        Dir[Hajimari.root.join('**', '*')].each do |path|
          FileUtils.rm_f(path) if File.file?(path) && !@saved_fixture_files.key?(path)
        end
        @saved_fixture_files.each { |path, content| File.binwrite(path, content) }
      end
    end
  end
end
