require "test_helper"

class AdminReferencesTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup { sign_in_as(users(:admin)) }

  test "admin starts an import" do
    assert_enqueued_with(job: ImportReferenceJob) { post admin_reference_import_path(references(:capybara_nl)) }
  end

  test "admin sees the import error" do
    references(:capybara_nl).update!(import_status: "failed", import_error: "Page not found: Capibara")
    get admin_references_path

    assert_select "[role=alert]", text: /Page not found: Capibara/
  end
end
