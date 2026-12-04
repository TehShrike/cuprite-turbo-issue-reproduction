require "sinatra/base"

class App < Sinatra::Base
  get "/" do
    erb :form
  end

  post "/save" do
    content_type "text/vnd.turbo-stream.html"

    erb :saved
  end
end
