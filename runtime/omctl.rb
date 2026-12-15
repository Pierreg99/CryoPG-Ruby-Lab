require "ruby_om"
def usage
  warn "omctl info | compile FILE | diagnose FILE | manifest FILE | verify-manifest FILE MANIFEST | verify FILE SHA256 | profile compat|jit|diagnostic"
  exit 2
end
begin
  command,*args = ARGV
  result = case [command,args.size]
  when ["info",0] then RubyOM::SDK.info
  when ["compile",1]
    RubyOM::Compiler.inspect_source(File.binread(args.first,65_537).force_encoding(Encoding::UTF_8))
  when ["diagnose",1]
    RubyOM::Compiler.diagnostics(File.binread(args.first,65_537).force_encoding(Encoding::UTF_8))
  when ["manifest",1] then RubyOM::Package.manifest(args.first)
  when ["verify-manifest",2] then RubyOM::Package.verify_manifest(args[0], JSON.parse(File.binread(args[1],16_385),max_nesting:8))
  when ["verify",2] then RubyOM::Package.verify(*args)
  when ["profile",1] then {flags: RubyOM::Policy.flags(args.first)}
  else usage
  end
  puts JSON.pretty_generate(result)
  exit 3 if %w[verify verify-manifest].include?(command) && !result[:verified]
  exit 3 if command == "diagnose" && !result[:success]
rescue ArgumentError, SystemCallError, SyntaxError, NotImplementedError, JSON::ParserError => e
  warn e.message
  exit 2
end
