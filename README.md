# Whatsapp messaging app

This is a tutorial to install a whatsapp messaging on your Rails app. It uses [Wapi](https://panel.whapi.cloud/dashboard), an Whatsapp API with a free tier.

## Step 1: Setting up Wapi

1. Create an account here: [whapi.cloud](https://whapi.cloud/)
2. You will get a free TRIAL channel for 1 week. Set it up, scan te QR code with you phone. Scanning creates a chatbot on Whapi, and the chatbot phone number is your phone number (no worries, there is no bad side effect to it).
3. 

![1796131888707](image/README/1796131888707.png)

3. Click on the channel, then in the channel page. First, grab your API key on that page for later. Then, click on "Settings".

![1796132093884](image/README/1796132093884.png)

4. Keep that setting page opened ready for Step 3.

![1796132125903](image/README/1796132125903.png)


## Step 2: setup  the Rails app

Make sure you have a Rails app with a Message model, the message to and from Whatsapp will be saved using this Model.

The Message model shold have a `wa_chat_id`(that olds the Whatsapp chat id, e.g. "13135555657@s.whatsapp.net")

### 1. Setup a Whatsapp service

A service in Rails is a special `class` that stores all the method related to an external service, perfect for our Whatsapp API methods!

Create `app/services/whatsapp.rb` with:

```Ruby
# app/services/whatsapp.rb
require "net/http"

class Whatsapp
  BASE_URL = "https://gate.whapi.cloud"

  def self.send_text(chat_id, text)
    post("/messages/text", { to: chat_id, body: text })
  end

  def self.send_image(chat_id, image_url, caption = nil)
    post("/messages/image", { to: chat_id, media: image_url, caption: caption })
  end

  def self.create_group(name, phone_numbers)
    post("/groups", { subject: name, participants: phone_numbers })
  end

  def self.post(path, body)
    response = Net::HTTP.post(
      URI(BASE_URL + path),
      body.to_json,
      "Content-Type" => "application/json",
      "Authorization" => "Bearer #{ENV['WHAPI_TOKEN']}"
    )
    JSON.parse(response.body)
  end
end
```

As you can see, we need an API, in `.env` add your Whapi key:

```Shell
# .env
WHAPI_TOKEN=XXXXXXXXXXXXXXXXXXXX
```

### 2. Create an endpoint for Whatsapp

In your router, add this whatsapp webhook route:

```Shell
# app/routes.rb

# [...]
post "/whatsapp/webhook/messages", to: "whatsapp_webhooks#create"
# [...]
```

Create a new controller: `rails g controller WhatsappWebhooksController` with this inside:

```Ruby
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

      caption = <<~TEXT
        *🤖 Hi, I'm the bot!*

        Here's what I can do:
        - `/bot` say hello
        - `/bot weather` get the forecast
      
        > _Made with Rails by Le Wagon students_
      TEXT

      if message.dig(:text, :body).to_s.start_with?("/bot")
        Whatsapp.send_text(message[:chat_id], "Hi, I'm the bot 👋")
        Whatsapp.send_text(message[:chat_id], "*Hi*, I'm _stylish_ 👋")
        Whatsapp.send_image(
          message[:chat_id],
          "https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=800",
          caption
        )
      end
    end

    head :ok
  end
end
```

**Important note:** my Message has an author and a body, adapt it to your model. ``message[:from_name]`` gives you the Whatsapp user name (e.g. Yann Klein)

Example:

```Shell
<Message:0x00007c0c801dcaf0
 id: 2,
 chat_id: "1203634310500551@g.us",
 author: "Yann Klein",
 body: "/bot hi!",
 created_at: "2026-12-01 12:50:37.957587000 +0000",
 updated_at: "2026-12-01 12:50:37.957587000 +0000">
```

The code implemented in this controller replies ``Hi, I'm the bot 👋`` to any message starting with `/bot`.

**Last step: When you're done, git add, commit and push to git and heroku.**

## Step 3: Last setup and first message

1. On Whapi, in Settings, set the Webhook URL. It depends on your heroku app name: `https://MY_HEROKU_APP.herokuapp.com/whatsapp/webhook`
2. Click "Check webhook", it should get green, if not, call your teacher for help.

![1796132125903](https://file+.vscode-resource.vscode-cdn.net/Users/kleinyann/code/yannklein/batch-2403/whatsapp-test/image/README/1796132125903.png)

3. On your Whatsapp, create a group with you and your teammates. Send a `/bit Hi!` in the group. The bot should reply to you.
