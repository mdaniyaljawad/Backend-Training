# frozen_string_literal: true

require 'debug'
require_relative '../lib/car_garage'

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  # The deliberately failing debugger demo only runs with `rspec --tag debug_demo`.
  config.filter_run_excluding debug_demo: true
end
