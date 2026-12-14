require_relative "../lib/cryopg"
p CryoPG::Performance.measure(iterations: 1000) { CryoPG::Core.summarize(1..100) }
