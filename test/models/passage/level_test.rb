require "test_helper"

class Passage::LevelTest < ActiveSupport::TestCase
  test "suggest rates short words and sentences low" do
    assert_equal 1, Passage::Level.suggest("De kat zit. Ik zie de pop. Wij zijn in de zon.")
  end

  test "suggest rates long words and sentences high" do
    text = "Internationale organisaties onderzoeken voortdurend gecompliceerde wetenschappelijke vraagstukken " \
           "betreffende klimaatverandering, energievoorziening en grondstoffenschaarste binnen ontwikkelingslanden."

    assert_equal 8, Passage::Level.suggest(text)
  end

  test "suggest stays between 1 and 8" do
    assert_includes 1..8, Passage::Level.suggest("")
  end

  test "avi_label maps level 3 to M4" do
    assert_equal "M4", Passage::Level.avi_label(3)
  end

  test "avi_label maps level 8 to E6" do
    assert_equal "E6", Passage::Level.avi_label(8)
  end
end
