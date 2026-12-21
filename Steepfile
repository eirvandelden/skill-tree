require "bundler"
require "pathname"

# appkit ships its own signatures in the gem; they are not in the RBS collection.
appkit_sig = Pathname(Bundler.load.specs["appkit"].first.full_gem_path).join("sig")

target :app do
  collection_config "rbs_collection.yaml"
  signature "sig"
  signature "sig_manual"
  signature appkit_sig.relative_path_from(Pathname.pwd).to_s
  library "net-http", "uri"
  check "app", "lib", inline: true
end
