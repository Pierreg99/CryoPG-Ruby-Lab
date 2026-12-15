require "rbconfig"
files=Dir.glob("{lib,apps,software,test,scripts,packaging}/**/*.rb")+Dir.glob("exe/*")
files.each do |path|
  abort "Syntax failure: #{path}" unless system(RbConfig.ruby,"-c",path,out:File::NULL)
end
puts "#{files.size} Ruby files passed syntax check"
