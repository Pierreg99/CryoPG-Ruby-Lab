require "tmpdir"
require "fileutils"
Dir.mktmpdir do |dir|
  current = File.join(dir, "current")
  old = File.join(dir, "v1")
  candidate = File.join(dir, "v2")
  File.write(old, "healthy")
  File.write(candidate, "unhealthy")
  File.symlink(old, current)
  switch = lambda do |target|
    temp = current + ".next"
    File.symlink(target, temp)
    File.rename(temp, current)
  end
  switch.call(candidate)
  switch.call(old) unless File.read(current) == "healthy"
  abort "rollback failed" unless File.readlink(current) == old && File.read(current) == "healthy"
  puts "Local rollback drill passed"
end
