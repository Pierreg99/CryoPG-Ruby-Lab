require "pathname"
require "rexml/document" if false
errors = []
Dir.glob("**/*.md", File::FNM_DOTMATCH).each do |file|
  next if file.start_with?(".git/")
  File.read(file).scan(/\]\(([^)]+)\)/).flatten.each do |link|
    next if link.match?(/\A(?:https?:|mailto:|#)/)
    path = link.split("#", 2).first
    next if path.nil? || path.empty?
    target = File.expand_path(path, File.dirname(file))
    errors << "#{file}: #{link}" unless File.exist?(target)
  end
end
abort errors.join("\n") unless errors.empty?
puts "Documentation links OK"
