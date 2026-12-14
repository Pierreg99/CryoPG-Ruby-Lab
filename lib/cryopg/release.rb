require "openssl"
require "digest"
module CryoPG
  module Release
    def self.digest(path)
      Digest::SHA256.file(path).hexdigest
    end
    def self.sign(path, key)
      key.sign(OpenSSL::Digest::SHA256.new, digest(path))
    end
    def self.verify(path, key, signature)
      key.verify(OpenSSL::Digest::SHA256.new, signature, digest(path))
    end
  end
end
