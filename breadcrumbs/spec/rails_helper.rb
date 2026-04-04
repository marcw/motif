# typed: false
# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"

require "rails"
require "action_controller/railtie"
require "action_view/railtie"
require "view_component"

module Dummy
  class Application < Rails::Application
    config.eager_load = false
    config.secret_key_base = "test-secret"
  end
end

Dummy::Application.initialize! unless Dummy::Application.initialized?

require "rspec/rails"
require "view_component/test_helpers"
require "view_component/system_test_helpers"
require "capybara/rspec"
require "motif/breadcrumbs"

RSpec.configure do |config|
  config.include ViewComponent::TestHelpers, type: :component
  config.include ViewComponent::SystemTestHelpers, type: :component
  config.include Capybara::RSpecMatchers, type: :component
end
