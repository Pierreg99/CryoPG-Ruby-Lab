require "fileutils"
require "tmpdir"
require "rbconfig"
module CryoInstaller
  ROOT = File.expand_path("..",__dir__)
  CONTENT = %w[lib exe software apps assets plugins docs Gemfile Gemfile.lock cryopg-ruby-lab.gemspec README.md README.de.md].freeze
  def self.install(prefix)
    abort "Ruby 3.3+ required" if Gem::Version.new(RUBY_VERSION) < Gem::Version.new("3.3")
    target = File.expand_path(prefix)
    abort "Refusing to overwrite existing destination: #{target}" if File.exist?(target) || File.symlink?(target)
    parent = File.dirname(target)
    FileUtils.mkdir_p(parent)
    Dir.mktmpdir(".cryopg-install-",parent) do |tmp|
      payload = File.join(tmp,"payload")
      FileUtils.mkdir_p(payload)
      CONTENT.each { |name| FileUtils.cp_r(File.join(ROOT,name),payload) }
      abort "Destination appeared during install" if File.exist?(target) || File.symlink?(target)
      File.rename(payload,target)
    end
    puts "Installed to #{target}"
    puts "Run ruby #{File.join(target,'exe','cryo-software')} help"
    puts "For SQLite and GUI: cd to install directory, bundle install, configure Tcl/Tk."
  end
end
abort "Usage: ruby packaging/install.rb PREFIX" unless ARGV.size == 1
CryoInstaller.install(ARGV.first)
