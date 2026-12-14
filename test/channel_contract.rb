ENV["RAILS_ENV"] = "test"
require_relative "../apps/rails/config/environment"
require "minitest/autorun"
require "action_cable/channel/test_case"
class EchoChannelTest < ActionCable::Channel::TestCase
  tests EchoChannel
  def test_echo
    subscribe
    assert subscription.confirmed?
    perform :echo, text: "hello"
    assert_equal "hello", transmissions.last["text"]
  end
  def test_oversize
    subscribe
    before = transmissions.size
    perform :echo, text: "x" * 513
    assert_equal before, transmissions.size
  end
end
