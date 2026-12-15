# Identical deterministic language probes on interpreter and JIT; no machine-specific fields.
require "json"
result = {}
result[:pattern] = case {name:"Ruby", versions:[3,4]} 
                  in {name: String => name, versions:[Integer => major,Integer => minor]} then [name,major,minor]
                  end
result[:keyword] = (->(a:,b: 2) { a+b }).call(a:5)
result[:unicode] = ["Grüße".length,"Grüße".bytesize,"e\u0301".unicode_normalize(:nfc)]
result[:bignum] = (2**130 + 1).to_s
result[:rational] = (Rational(1,3)+Rational(1,6)).to_s
result[:fiber] = Fiber.new { Fiber.yield 4; 5 }.then { |f| [f.resume,f.resume] }
result[:thread] = Thread.new { (1..10).sum }.value
result[:exception] = begin
  raise ArgumentError,"fixture"
rescue ArgumentError => error
  [error.class.name,error.message,error.backtrace.first.include?("language_fixtures.rb")]
end
result[:ractor] = Ractor.new { [2,3,5].sum }.take
result[:gc] = 100.times.map { |i| [i.to_s,i] }.sum(&:last)
result[:hot] = 100.times.map { (0...100).sum }.uniq
puts JSON.generate(result)
