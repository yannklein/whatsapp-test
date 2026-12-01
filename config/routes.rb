Rails.application.routes.draw do
  root to: "pages#home"
  get "up" => "rails/health#show", as: :rails_health_check

  match "/whatsapp/webhook(/*event)", to: "whatsapp_webhooks#create", via: :all
end
