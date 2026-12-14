class EchoChannel < ActionCable::Channel::Base
  def subscribed
    transmit({status: "connected"})
  end
  def echo(data)
    text = data["text"]
    return unless text.is_a?(String) && text.bytesize <= 512
    transmit({text: text})
  end
end
