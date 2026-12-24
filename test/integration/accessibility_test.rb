require "test_helper"

class AccessibilityTest < ActionDispatch::IntegrationTest
  test "kid turns the font off and on" do
    sign_in_as(users(:kid))
    get edit_accessibility_path

    assert_select "button", text: /OpenDyslexic/
    patch accessibility_path, params: { user: { dyslexia_font: "false" } }

    assert_not users(:kid).reload.dyslexia_font?
    follow_redirect!

    assert_select "body[data-font=dyslexic]", count: 0

    patch accessibility_path, params: { user: { dyslexia_font: "true" } }

    assert_predicate users(:kid).reload, :dyslexia_font?
  end

  test "administrator changes their own setting" do
    sign_in_as(users(:admin))
    patch accessibility_path, params: { user: { dyslexia_font: "true" } }

    assert_predicate users(:admin).reload, :dyslexia_font?
  end

  test "the screen ignores a user id" do
    sign_in_as(users(:kid))
    other_id = users(:other_kid).id
    patch accessibility_path, params: { user: { dyslexia_font: "false", id: other_id }, id: other_id }

    assert_not users(:other_kid).reload.dyslexia_font?
    assert_not users(:kid).reload.dyslexia_font?
  end

  test "the start screen links to the screen" do
    sign_in_as(users(:kid))
    get root_path

    assert_select "a[href=?]", edit_accessibility_path
  end
end
