require "ruby_om"
def usage
  warn "omctl info | compile FILE | verify FILE SHA256 | profile compat|jit|diagnostic"
  exit 2
end
begin
  command,*args = ARGV
  result = case [command,args.size]
  when ["info",0] then RubyOM::SDK.info
  when ["compile",1]
    RubyOM::Compiler.inspect_source(File.binread(args.first,65_537).force_encoding(Encoding::UTF_8))
  when ["verify",2] then RubyOM::Package.verify(*args)
  when ["profile",1] then {flags: RubyOM::Policy.flags(args.first)}
  else usage
  end
  puts JSON.pretty_generate(result)
  exit 3 if command == "verify" && !result[:verified]
rescue ArgumentError, SystemCallError, SyntaxError, NotImplementedError => e
  warn e.message
  exit 2
end
