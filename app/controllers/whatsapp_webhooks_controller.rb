class WhatsappWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  skip_before_action :authenticate_user!, raise: false

  def create
    (params[:messages] || []).each do |message|
    next if message[:source] == "api"
    next unless message[:type] == "text"
    next unless message[:chat_id].to_s.end_with?("@g.us") # groups only, no private chats

      Message.create!(
        chat_id: message[:chat_id],      # the group id, ends with @g.us
        author:  message[:from_name],
        body:    message.dig(:text, :body)
      )

      if message.dig(:text, :body).to_s.start_with?("/bot")
        Whatsapp.send_text(message[:chat_id], "Hi, I'm the bot 👋")
      end
    end

    head :ok
  end
end