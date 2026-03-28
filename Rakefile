require 'rake/testtask'
Rake::TestTask.new(:test) do |test|
  test.libs << 'lib' << 'test'
  # test.pattern = 'test/**/*_test.rb'
  test.pattern = 'test/services/*_test.rb'
  test.verbose = true
end

task default: :test
