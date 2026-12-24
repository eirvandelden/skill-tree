class ImportReferenceJob < ApplicationJob
  queue_as :default

  #: (Reference) -> void
  def perform(reference)
    reference.run_import
  end
end
