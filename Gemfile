source "https://rubygems.org"
gemspec
gem "rake", "~> 13.2"
gem "minitest", "~> 5.25"
gem "rspec", "~> 3.13"
group :web do
  gem "rails", "~> 8.0"
  gem "puma", "~> 7.2", ">= 7.2.3"
  gem "graphql", "~> 2.5"
  gem "thor", "~> 1.4"
  gem "sinatra", "~> 4.1"
  gem "rackup", "~> 2.2"
  gem "rack-test", "~> 2.2"
end
group :integrations do
  gem "discordrb", "~> 3.5"
  gem "redis", "~> 5.0"
  gem "sqlite3", "~> 2.1"
end
group :quality do
  gem "bundler-audit", "~> 0.9"
  gem "brakeman", "~> 7.0"
end
