require "minitest/autorun"
require "tmpdir"
require_relative "../lib/cryopg"
require_relative "../lib/cryopg/rate_limit"
require_relative "../lib/cryopg/release"
class FinalTest < Minitest::Test
  def test_rate_limit
    now = 0
    limit = CryoPG::RateLimit.new(limit: 2, window: 10, clock: -> { now })
    assert limit.allow?
    assert limit.allow?
    refute limit.allow?
    now = 10
    assert limit.allow?
  end
  def test_gem_contract
    assert_equal [:status, :service, :version], CryoPG::API.health.keys
    assert_match(/\A\d+\.\d+\.\d+\z/, CryoPG::VERSION)
    assert_equal 2, CryoPG::Core.method(:summarize).call([1, 3])[:mean]
  end
  def test_release_signature_and_tampering
    Dir.mktmpdir do |dir|
      path = File.join(dir, "gem")
      File.write(path, "package")
      key = OpenSSL::PKey::RSA.generate(2048)
      sig = CryoPG::Release.sign(path, key)
      assert CryoPG::Release.verify(path, key.public_key, sig)
      File.write(path, "tampered")
      refute CryoPG::Release.verify(path, key.public_key, sig)
    end
  end
end
