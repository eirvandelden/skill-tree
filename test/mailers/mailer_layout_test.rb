require "test_helper"

class MailerLayoutTest < ActiveSupport::TestCase
  test "the text layout renders its content once" do
    assert_equal 1, render_in_layout(:text).scan("MAIL BODY").size
  end

  test "the html layout renders its content and one document" do
    html = render_in_layout(:html)

    assert_equal 1, html.scan("MAIL BODY").size
    assert_equal 1, html.scan("<!DOCTYPE html>").size
  end

  private

  def render_in_layout(format)
    ApplicationController.renderer.render(inline: "MAIL BODY", layout: "mailer", formats: [ format ])
  end
end
