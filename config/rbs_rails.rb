RbsRails.configure do |config|
  # appkit ships its own signatures for its engine models.
  config.ignore_model_if { |klass| klass.name.to_s.start_with?("Appkit::") }
end
