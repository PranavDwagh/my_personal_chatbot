#!/usr/bin/env ruby
# this one runs on CLI
require 'httparty'
require 'json'
require 'colorize'

class PersonalChatbot
  OLLAMA_URL = 'http://localhost:11434/api/generate'
  MODEL_NAME = 'llama3.2'  # You can also use: mistral, phi, tinyllama

  def initialize(personal_data_file)
    @personal_data = load_personal_data(personal_data_file)
    @system_prompt = build_system_prompt
    @conversation_history = []
  end

  def load_personal_data(file_path)
    JSON.parse(File.read(file_path))
  end

  def build_system_prompt
    <<~PROMPT
      You are a personal assistant AI that answers questions about the following person. 
      Use ONLY the information provided below to answer questions. If asked about something 
      not in the data, politely say you don't have that information.
      
      PERSONAL INFORMATION:
      #{JSON.pretty_generate(@personal_data)}
      
      Be conversational, friendly, and helpful. Keep responses concise but informative.
    PROMPT
  end

  def chat(user_message)
    puts "\n🤖 Thinking...".yellow

    prompt = build_prompt(user_message)
    
    begin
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
        @conversation_history << { role: 'user', content: user_message }
        @conversation_history << { role: 'assistant', content: bot_response }
        return bot_response
      else
        return "Error: Unable to get response from Ollama. Make sure Ollama is running."
      end
    rescue Errno::ECONNREFUSED
      return "Error: Cannot connect to Ollama. Please make sure Ollama is running.\nRun: ollama serve"
    rescue => e
      return "Error: #{e.message}"
    end
  end

  def build_prompt(user_message)
    prompt = @system_prompt + "\n\n"
    
    # Add conversation history
    @conversation_history.last(4).each do |msg|
      prompt += "#{msg[:role].capitalize}: #{msg[:content]}\n\n"
    end
    
    prompt += "User: #{user_message}\n\nAssistant:"
    prompt
  end

  def start
    puts "=" * 60
    puts "🤖  PERSONAL AI CHATBOT".green.bold
    puts "=" * 60
    puts "\nHi! I'm your personal AI assistant. Ask me anything about my info!".cyan
    puts "Type 'quit' or 'exit' to end the conversation.\n".light_black
    puts "=" * 60

    loop do
      print "\n👤 You: ".blue.bold
      user_input = gets.chomp.strip

      break if ['quit', 'exit', 'bye'].include?(user_input.downcase)

      if user_input.empty?
        puts "Please ask a question!".red
        next
      end

      response = chat(user_input)
      puts "\n🤖 Bot: ".green.bold + response.light_white
    end

    puts "\n" + "=" * 60
    puts "👋 Goodbye! Have a great day!".cyan.bold
    puts "=" * 60 + "\n"
  end
end

# Check if Ollama is available
def check_ollama
  print "Checking Ollama connection...".yellow
  begin
    response = HTTParty.get('http://localhost:11434/api/tags', timeout: 5)
    if response.success?
      puts " ✓".green
      return true
    end
  rescue
    puts " ✗".red
    puts "\n⚠️  Ollama is not running!".red.bold
    puts "\nPlease install and start Ollama:".yellow
    puts "1. Install: brew install ollama".cyan
    puts "2. Start: ollama serve &".cyan
    puts "3. Pull model: ollama pull llama3.2".cyan
    puts "\nFor more info: https://ollama.ai".light_black
    return false
  end
end

# Main execution
if __FILE__ == $0
  data_file = File.join(__dir__, 'personal_data.json')
  
  unless File.exist?(data_file)
    puts "Error: personal_data.json not found!".red
    exit 1
  end

  exit 1 unless check_ollama

  chatbot = PersonalChatbot.new(data_file)
  chatbot.start
end
