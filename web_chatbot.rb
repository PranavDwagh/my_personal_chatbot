#!/usr/bin/env ruby

require 'sinatra'
require 'sinatra/json'
require 'httparty'
require 'json'

class WebChatbot < Sinatra::Base
  OLLAMA_URL = 'http://localhost:11434/api/generate'
  MODEL_NAME = 'llama3.2'

  configure do
    set :port, 4567
    set :bind, '0.0.0.0'
    set :public_folder, File.join(__dir__, 'public')
    set :views, File.join(__dir__, 'views')
    enable :sessions
    set :session_secret, ENV.fetch('SESSION_SECRET') { SecureRandom.hex(64) }
  end

  def self.load_personal_data
    data_file = File.join(__dir__, 'personal_data.json')
    JSON.parse(File.read(data_file))
  end

  def self.build_system_prompt
    personal_data = load_personal_data
    <<~PROMPT
      You are a personal assistant AI that answers questions about the following person. 
      Use ONLY the information provided below to answer questions. If asked about something 
      not in the data, politely say you don't have that information.
      
      PERSONAL INFORMATION:
      #{JSON.pretty_generate(personal_data)}
      
      Be conversational, friendly, and helpful. Keep responses concise but informative.
    PROMPT
  end

  SYSTEM_PROMPT = build_system_prompt

  before do
    session[:conversation_history] ||= []
  end

  get '/' do
    erb :index
  end

  post '/chat' do
    content_type :json
    
    begin
      data = JSON.parse(request.body.read)
      user_message = data['message']

      return { error: 'Message is required' }.to_json if user_message.nil? || user_message.strip.empty?

      # Build prompt with conversation history
      prompt = SYSTEM_PROMPT + "\n\n"
      session[:conversation_history].last(4).each do |msg|
        prompt += "#{msg['role'].capitalize}: #{msg['content']}\n\n"
      end
      prompt += "User: #{user_message}\n\nAssistant:"

      # Call Ollama API
      response = HTTParty.post(
        OLLAMA_URL,
        body: {
          model: MODEL_NAME,
          prompt: prompt,
          stream: false,
          options: {
            temperature: 0.7,
            top_p: 0.9
          }
        }.to_json,
        headers: { 'Content-Type' => 'application/json' },
        timeout: 60
      )

      if response.success?
        result = JSON.parse(response.body)
        bot_response = result['response']
        
        # Save to conversation history
        session[:conversation_history] << { 'role' => 'user', 'content' => user_message }
        session[:conversation_history] << { 'role' => 'assistant', 'content' => bot_response }

        { response: bot_response }.to_json
      else
        { error: 'Unable to get response from Ollama' }.to_json
      end

    rescue Errno::ECONNREFUSED
      { error: 'Cannot connect to Ollama. Please make sure Ollama is running.' }.to_json
    rescue => e
      { error: e.message }.to_json
    end
  end

  post '/clear' do
    content_type :json
    session[:conversation_history] = []
    { success: true }.to_json
  end

  get '/health' do
    content_type :json
    begin
      response = HTTParty.get('http://localhost:11434/api/tags', timeout: 5)
      if response.success?
        { status: 'ok', ollama: 'connected' }.to_json
      else
        { status: 'error', ollama: 'disconnected' }.to_json
      end
    rescue
      { status: 'error', ollama: 'disconnected' }.to_json
    end
  end

  run! if app_file == $0
end
