Rails.application.routes.draw do
  root to: "pages#home"
  get "up" => "rails/health#show", as: :rails_health_check

  post "/whatsapp/webhook/messages", to: "whatsapp_webhooks#create"
  match "/whatsapp/webhook/messages", to: "whatsapp_webhooks#create", via: [:get, :post]
end
