class WhatsappWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  skip_before_action :authenticate_user!, raise: false

  def create
    (params[:messages] || []).each do |message|
      next if message[:from_me]          # ignore the bot's own messages
      next unless message[:type] == "text"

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