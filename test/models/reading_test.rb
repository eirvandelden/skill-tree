require "test_helper"

class ReadingTest < ActiveSupport::TestCase
  setup do
    @kid = users(:kid)
  end

  test "complete! stores the completion time" do
    reading = Reading.complete!(user: @kid, passage: passages(:pizza_nl_one))

    assert_not_nil reading.completed_at
    assert_nil reading.archived_at
  end

  test "unarchived excludes archived readings" do
    reading = Reading.complete!(user: @kid, passage: passages(:pizza_nl_one))
    reading.update!(archived_at: Time.current)

    assert_not_includes Reading.unarchived, reading
  end

  test "complete! archives the topic readings after the last unread passage" do
    first = Reading.complete!(user: @kid, passage: passages(:pizza_nl_one))

    assert_nil first.reload.archived_at

    Reading.complete!(user: @kid, passage: passages(:pizza_nl_two))

    assert_equal 0, Reading.unarchived.where(user: @kid).count
  end

  test "archived readings stay in the database" do
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_one))
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_two))

    assert_equal 2, Reading.where(user: @kid).count
    assert_equal 2, Reading.where(user: @kid).where.not(archived_at: nil).count
  end

  test "all passages are unread after the reset" do
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_one))
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_two))
    picks = ActiveRecord::Base.uncached { 20.times.map { Passage.next_for(@kid, topics(:pizza)).id }.uniq }

    assert_equal [ passages(:pizza_nl_one).id, passages(:pizza_nl_two).id ].sort, picks.sort
  end

  test "readings of another kid are not archived" do
    other = Reading.complete!(user: users(:other_kid), passage: passages(:pizza_nl_one))
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_one))
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_two))

    assert_nil other.reload.archived_at
  end
end
