require_relative "../lib/cryopg/advanced"
using CryoPG::Advanced::StringRefinement
puts "Ruby Lab!".cryo_slug
p CryoPG::Advanced.lazy_squares(5)
p CryoPG::Advanced.parallel_map([1, 2, 3]) { |n| n * 2 }
p CryoPG::Advanced.label(CryoPG::Advanced::Record.new(name: "Ruby", score: 95))
