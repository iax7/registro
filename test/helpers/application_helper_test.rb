# frozen_string_literal: true

require "test_helper"

# Tests ApplicationHelper view helpers.
class ApplicationHelperTest < ActionView::TestCase
  test "fa_text returns the correct icon" do
    html = fa_text :user_circle
    assert_equal '<i class="fa-solid fa-user-circle fa-fw " aria-hidden="true"></i>', html
  end

  test "fa_text returns icon and text" do
    html = fa_text :user_circle, "Circle"
    assert_equal '<i class="fa-solid fa-user-circle fa-fw " aria-hidden="true"></i>&nbsp;Circle', html
  end

  test "fa_text renders additional class" do
    html = fa_text :user_circle, class_name: "text-danger"
    assert_equal '<i class="fa-solid fa-user-circle fa-fw text-danger" aria-hidden="true"></i>', html
  end

  test "fa_text renders styled icon" do
    html = fa_text :user_circle, style: "vertical-align: middle;"
    assert_equal '<i class="fa-solid fa-user-circle fa-fw " style="vertical-align: middle;" aria-hidden="true"></i>', html
  end

  test "show_sex_symbol renders male symbol" do
    html = show_sex_symbol true
    assert_equal '<i class="fa-solid fa-male"></i>', html
  end

  test "show_sex_symbol renders female symbol" do
    html = show_sex_symbol false
    assert_equal '<i class="fa-solid fa-female female-color"></i>', html
  end

  test "show_sex_symbol renders with text" do
    html = show_sex_symbol true, show_text: true
    assert_match(%r{\A<i class="fa-solid fa-male"></i>&nbsp;}, html)
  end
end
