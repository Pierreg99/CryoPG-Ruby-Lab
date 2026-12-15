require "minitest/autorun"
require "open3"
require "rbconfig"
require "base64"
require "json"
class DesktopBridgeTest < Minitest::Test
  def test_literal_input_via_stdin
    bridge = File.expand_path("../apps/software-desktop/bridge.rb", __dir__)
    input = Base64.strict_encode64("| cat > /tmp/never-run")
    out, err, status = Open3.capture3(RbConfig.ruby, bridge, "textstats", "count", stdin_data: input)
    assert status.success?, err
    assert_equal 5, JSON.parse(out)["words"]
  end
end
