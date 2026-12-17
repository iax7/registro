ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  class TestCase
    fixtures :all

    def with_current_event(event)
      original = Event.method(:current)
      Event.define_singleton_method(:current) { event }
      yield
    ensure
      Event.define_singleton_method(:current, original)
    end
  end
end
