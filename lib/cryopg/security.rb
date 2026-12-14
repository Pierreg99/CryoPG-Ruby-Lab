require "openssl"
module CryoPG
  module Security
    def self.signature(secret, payload)
      raise ArgumentError, "empty secret" if secret.empty?
      OpenSSL::HMAC.hexdigest("SHA256", secret, payload)
    end
    def self.valid_signature?(secret, payload, received)
      expected = signature(secret, payload)
      received.is_a?(String) && received.bytesize == expected.bytesize &&
        OpenSSL.fixed_length_secure_compare(expected, received)
    end
  end
end
