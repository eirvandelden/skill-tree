require "application_system_test_case"

class KidFlowSystemTest < ApplicationSystemTestCase
  MIN_TOUCH_TARGET = 96

  setup do
    @kid = users(:kid)
    system_sign_in_as(@kid)

    assert_current_path root_path

    assert_selector "a.tile"
  end

  test "tiles are big touch targets with emoji" do
    visit exercise_path("text")

    sizes = tile_sizes

    assert_not_empty sizes
    sizes.each { |size| assert_operator size.min, :>=, MIN_TOUCH_TARGET }
    assert_text "🍕"
  end

  test "kid reads in OpenDyslexic and can turn it off" do
    visit root_path

    assert_includes body_font_family, "OpenDyslexic"

    @kid.update!(dyslexia_font: false)
    visit root_path

    assert_not_includes body_font_family, "OpenDyslexic"
  end

  test "kid reads, switches language and hides a text in the browser" do
    visit passage_path(passages(:pizza_nl_one))

    assert_selector "article[lang=nl]"
    click_on "🇬🇧"

    assert_selector "article[lang=en]"
    assert_text "CC BY-SA 4.0"

    click_on "🚫 Niet meer weergeven"

    assert_selector "article"
  end

  private

  def body_font_family
    page.evaluate_script("getComputedStyle(document.body).fontFamily")
  end

  def tile_sizes
    page.evaluate_script(<<~JS).map { |width, height| [ width, height ] }
      Array.from(document.querySelectorAll("a.tile, button.tile, .tile button")).map((element) => {
        const box = element.getBoundingClientRect()
        return [box.width, box.height]
      })
    JS
  end
end
