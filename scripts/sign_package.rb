require "openssl"
require_relative "../lib/cryopg/release"
path = ARGV.fetch(0)
key = OpenSSL::PKey::RSA.generate(2048)
signature = CryoPG::Release.sign(path, key)
File.binwrite(path + ".sig", signature)
File.write(path + ".pub", key.public_key.to_pem)
File.write(path + ".sha256", CryoPG::Release.digest(path) + "\n")
abort "signature invalid" unless CryoPG::Release.verify(path, key.public_key, signature)
puts "Ephemeral test signature verified; not a publisher identity"
