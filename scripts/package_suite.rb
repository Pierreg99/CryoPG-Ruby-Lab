require "fileutils"
require "digest"
require "rbconfig"
require "json"
root=File.expand_path("..",__dir__)
out=File.join(root,"dist")
FileUtils.mkdir_p(out)
dir=File.join(out,"cryopg-ruby-suite-v3")
abort "package staging exists" if File.exist?(dir)
FileUtils.mkdir_p(dir)
%w[lib exe software apps assets plugins docs packaging Gemfile Gemfile.lock cryopg-ruby-lab.gemspec README.md README.de.md].each { |p| FileUtils.cp_r(File.join(root,p),dir) }
archive=File.join(out,"cryopg-ruby-suite-v3-#{ARGV.fetch(0)}.tar.gz")
abort "archive creation failed" unless system("tar","-czf",File.basename(archive),File.basename(dir),chdir:out)
File.write(archive+".sha256",Digest::SHA256.file(archive).hexdigest+"\n")
puts JSON.generate({archive:archive,platform:RUBY_PLATFORM})
