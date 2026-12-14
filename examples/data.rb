require_relative "../lib/cryopg"
p CryoPG::Data.aggregate("category,amount\nbooks,12\nbooks,8\nfood,5\n")
