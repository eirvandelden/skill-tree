require "test_helper"

class ReferenceTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include HttpTestHelper

  test "counterpart must be the other language" do
    reference = references(:capybara_nl)
    reference.counterpart = references(:pizza_nl)

    assert_not reference.valid?
    assert_includes reference.errors.details[:counterpart].pluck(:error), :same_language
  end

  test "counterpart is mutual" do
    references(:capybara_nl).update!(counterpart: references(:capybara_en))

    assert_equal references(:capybara_nl), references(:capybara_en).reload.counterpart
  end

  test "counterpart cannot already be paired elsewhere" do
    reference = references(:capybara_en)
    reference.counterpart = references(:pizza_nl)

    assert_not reference.valid?
  end

  test "language comes from the source" do
    assert_equal "nl", references(:pizza_nl).language
  end

  test "import enqueues the job" do
    assert_enqueued_with(job: ImportReferenceJob, args: [ references(:capybara_nl) ]) do
      references(:capybara_nl).import
    end
    assert_equal "importing", references(:capybara_nl).import_status
  end

  test "records the import status and error" do
    reference = references(:capybara_nl)
    reference.source.define_singleton_method(:import) { |_| raise Source::Wikipedia::ImportError, "boom" }
    reference.run_import

    assert_equal "failed", reference.import_status
    assert_equal "boom", reference.import_error
  end

  test "a network failure ends the import as failed with a readable error" do
    reference = references(:capybara_nl)
    reference.update!(import_status: "importing")
    with_http_start(->(*, **) { raise Net::ReadTimeout }) { reference.run_import }

    assert_equal "failed", reference.reload.import_status
    assert_match(/Import failed/, reference.import_error)
  end

  test "a database error while storing drafts ends the import as failed" do
    reference = references(:capybara_nl)
    reference.update!(import_status: "importing")
    reference.source.define_singleton_method(:import) { |_| raise ActiveRecord::RecordInvalid, Passage.new }
    reference.run_import

    assert_equal "failed", reference.reload.import_status
    assert_match(/Import failed/, reference.import_error)
  end
end
