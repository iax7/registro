# frozen_string_literal: true

require "test_helper"

# Tests Registry model behavior.
class RegistryTest < ActiveSupport::TestCase
  fixtures :events, :users, :registries, :guests

  setup do
    @event = events(:one)
    @not_paid = registries(:not_paid)
    @paid = registries(:paid)
  end

  test "#grand_total" do
    assert_equal 2000, @paid.grand_total
    assert_equal 100, @not_paid.grand_total
  end

  test "#amount_remaining" do
    assert_equal 0, @paid.amount_remaining
    assert_equal 90, @not_paid.amount_remaining
  end

  test "#paid" do
    assert @paid.paid?
    assert_not @not_paid.paid?
  end

  test "#totals" do
    with_current_event(@event) do
      totals = @paid.totals

      assert_kind_of Hash, totals
      assert_equal 7, totals.size
      assert_equal({ assist: 0, food: 200, lodging: 50, medicated: 0, pregnant: 1, total: 250, trans: 0 }, totals)
    end
  end

  test "#counts" do
    with_current_event(@event) do
      counts = @paid.counts

      assert_kind_of Hash, counts
      assert_equal 24, counts.size
    end
  end
end
