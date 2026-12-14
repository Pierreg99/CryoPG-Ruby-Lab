Rails.application.routes.draw do
  get "/health", to: "health#show"
  get "/turbo", to: "health#turbo"
  mount ActionCable.server => "/cable"
end
