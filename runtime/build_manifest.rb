require "json"
require "digest"
require "rbconfig"
root,work = ARGV
abort "expected repository and build directories" unless root && work
lock = JSON.parse(File.read(File.join(root,"runtime/upstream.json")))
binary = File.join(work,"prefix/bin/ruby")
archive = File.join(work,"upstream.tar.gz")
manifest = {
  format: "ruby-om-build-v1", upstream: lock,
  archive_sha256: Digest::SHA256.file(archive).hexdigest,
  overlay_sha256: Digest::SHA256.file(File.join(root,"runtime/patch.rb")).hexdigest,
  binary_sha256: Digest::SHA256.file(binary).hexdigest,
  ruby: RUBY_VERSION, engine: RUBY_ENGINE, platform: RUBY_PLATFORM,
  distribution: RubyOM::DISTRIBUTION, patch_revision: RubyOM::PATCH_REVISION,
  configure_args: RbConfig::CONFIG.fetch("configure_args"),
  compiler: RbConfig::CONFIG.fetch("CC")
}
abort "archive mismatch" unless manifest[:archive_sha256] == lock.fetch("sha256")
abort "revision mismatch" unless manifest[:patch_revision] == lock.fetch("revision")
File.write(File.join(work,"build-manifest.json"),JSON.pretty_generate(manifest)+"\n")
