# frozen_string_literal: true

require "test_helper"

# Tests Guest model behavior.
class GuestTest < ActiveSupport::TestCase
  fixtures :events, :users, :registries, :guests

  setup do
    @adult = guests(:adult)
    @child = guests(:child)
    @infant = guests(:infant)
    @event = events(:one)
  end

  test "female? returns false when male" do
    subject = Guest.new
    subject.is_male = true
    assert_not subject.female?
  end

  test "female? returns true when female" do
    subject = Guest.new
    subject.is_male = false
    assert subject.female?
  end

  test "relation returns me" do
    subject = Guest.new
    subject.relation = 0
    assert_equal "Titular", subject.relation_t
  end

  test "relation returns family" do
    subject = Guest.new
    subject.relation = 1
    assert_equal "Familiar", subject.relation_t
  end

  test "relation returns friend" do
    subject = Guest.new
    subject.relation = 2
    assert_equal "Amigo", subject.relation_t
  end

  test "relation returns other" do
    subject = Guest.new
    subject.relation = 3
    assert_equal "Otro", subject.relation_t
  end

  test "relations_to_show" do
    result = Guest.relations_to_show
    assert_kind_of Hash, result
    assert_equal 3, result.size
  end

  test "concatenates full name correctly" do
    @adult.validate
    assert_equal "Granados Córdova, Esteban Iván", @adult.full_name
  end

  test "name, lastname and nick are titleized" do
    @adult.validate
    assert_equal @adult.name.titleize.strip.squish.freeze, @adult.name
    assert_equal @adult.lastname.titleize.strip.squish.freeze, @adult.lastname
    assert_equal @adult.nick.titleize.strip.squish.freeze, @adult.nick
  end

  test "age is correct for adult" do
    assert @adult.adult?
    assert_not @adult.child?
  end

  test "age is correct for child" do
    assert_not @child.adult?
    assert @child.child?
  end

  test "age is correct for infant" do
    assert_not @infant.adult?
    assert_not @infant.child?
  end

  test "cost of services are correct for adult" do
    with_current_event(@event) do
      assert_equal @event.event_full_price, @adult.costs_per_service(:assist)
      assert_equal @event.food_full_price, @adult.costs_per_service(:food)
      assert_equal @event.lodging_full_price, @adult.costs_per_service(:lodging)
      assert_equal @event.transport_full_price, @adult.costs_per_service(:transport)
    end
  end

  test "cost of services are correct for child" do
    with_current_event(@event) do
      assert_equal 0, @child.costs_per_service(:assist)
      assert_equal @event.food_half_price, @child.costs_per_service(:food)
      assert_equal @event.lodging_half_price, @child.costs_per_service(:lodging)
      assert_equal @event.transport_half_price, @child.costs_per_service(:transport)
    end
  end

  test "cost of services are correct for infant" do
    with_current_event(@event) do
      assert_equal 0, @infant.costs_per_service(:assist)
      assert_equal 0, @infant.costs_per_service(:food)
      assert_equal 0, @infant.costs_per_service(:lodging)
      assert_equal 0, @infant.costs_per_service(:transport)
    end
  end

  test "assist cost is correct" do
    with_current_event(@event) do
      assert_equal @event.event_full_price, @adult.assist_cost
      assert_equal 0, @child.assist_cost
      assert_equal 0, @infant.assist_cost
    end
  end

  test "food cost is correct for adult" do
    food_attr = @adult.attributes.select { |k, _| k.to_s.match(/^f_[vsdl]\d$/) }
    requested = food_attr.select { |_, v| v }
    assert_equal 12, food_attr.size
    assert_equal 12, requested.size

    with_current_event(@event) do
      assert_equal @event.food_full_price * 12, @adult.food_cost
    end
  end

  test "food cost is correct for child" do
    food_attr = @child.attributes.select { |k, _| k.to_s.match(/^f_[vsdl]\d$/) }
    requested = food_attr.select { |_, v| v }
    assert_equal 12, food_attr.size
    assert_equal 8, requested.size

    with_current_event(@event) do
      assert_equal @event.food_half_price * 8, @child.food_cost
    end
  end

  test "food cost is correct for infant" do
    food_attr = @infant.attributes.select { |k, _| k.to_s.match(/^f_[vsdl]\d$/) }
    requested = food_attr.select { |_, v| v }
    assert_equal 12, food_attr.size
    assert_equal 8, requested.size

    with_current_event(@event) do
      assert_equal 0 * 8, @infant.food_cost
    end
  end

  test "lodging cost is correct" do
    lodging_attr = @adult.attributes.select { |k, _| k.to_s.match(/^l_[vsdl]$/) }
    requested = lodging_attr.select { |_, v| v }
    assert_equal 4, lodging_attr.size
    assert_equal 4, requested.size

    with_current_event(@event) do
      assert_equal @event.lodging_full_price * 4, @adult.lodging_cost
    end
  end

  test "transport cost is correct" do
    trans_attr = @adult.attributes.select { |k| k.to_s.match(/^t_[vsdl]\d$/) }
    requested = trans_attr.select { |_, v| v }
    assert_equal 8, trans_attr.size
    assert_equal 8, requested.size

    with_current_event(@event) do
      assert_equal @event.transport_full_price * 8, @adult.transport_cost
    end
  end

  test "total cost is correct" do
    with_current_event(@event) do
      assert_equal 1900, @adult.total
      assert_equal 250, @child.total
      assert_equal 0, @infant.total
    end
  end
end
