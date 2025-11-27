# 🤖 Personal AI Chatbot

A local AI chatbot that answers questions about your personal information using Ollama (completely free and runs locally).

## Features

- 🔒 **100% Local & Private** - All processing happens on your machine
- 💰 **Completely Free** - Uses open-source Ollama models
- 🌐 **Beautiful Web UI** - Modern chat interface with smooth animations
- 🎨 **CLI Interface** - Also available as a colorful command-line tool
- 💬 **Conversational** - Maintains context across the conversation
- ⚙️ **Customizable** - Easy to update personal information

## Prerequisites

1. **Ruby** (version 2.7 or higher)
   ```bash
   ruby --version
   ```

2. **Ollama** - Local AI model runner
   ```bash
   # Install on macOS
   brew install ollama
   
   # Or download from: https://ollama.ai
   ```

## Setup

1. **Install dependencies:**
   ```bash
   bundle install
   ```

2. **Start Ollama** (in a separate terminal):
   ```bash
   ollama serve
   ```

3. **Pull the AI model** (first time only):
   ```bash
   # For Llama 3.2 (recommended, ~2GB)
   ollama pull llama3.2
   
   # OR other options:
   # ollama pull mistral      # Fast and efficient (~4GB)
   # ollama pull phi          # Smaller model (~2GB)
   # ollama pull tinyllama    # Tiny but capable (~637MB)
   ```

4. **Customize your personal data:**
   - Edit `personal_data.json` with your actual information
   - The chatbot will use this data to answer questions

## Usage

### Option 1: Web UI (Recommended)

Start the web server:
```bash
ruby web_chatbot.rb
```

Then open your browser to: **http://localhost:4567**

### Option 2: Command Line

Run the CLI chatbot:
```bash
ruby chatbot.rb
# or
chmod +x chatbot.rb
./chatbot.rb
```

### Web UI Features

- 🎯 **Quick Suggestions** - Click preset questions to get started
- 💬 **Real-time Chat** - Smooth animations and responsive design
- 🔄 **Clear History** - Start fresh with one click
- 📱 **Mobile Friendly** - Works great on all devices
- 🎨 **Dark Theme** - Easy on the eyes with beautiful gradients

### CLI Example Conversation

```
🤖  PERSONAL AI CHATBOT
============================================================
Hi! I'm your personal AI assistant. Ask me anything about my info!
Type 'quit' or 'exit' to end the conversation.
============================================================

👤 You: What's your name?

🤖 Bot: My name is John Doe.

👤 You: What are your hobbies?

🤖 Bot: I enjoy photography, hiking, reading sci-fi novels, and playing guitar.

👤 You: Tell me about your work experience

🤖 Bot: I'm a Software Engineer at Tech Innovations Inc with 6 years of experience. 
I previously worked at Startup Labs from 2018-2020 and Digital Solutions Co from 2020-2022.

👤 You: quit
```

## Configuration

### Change the AI Model

Edit `chatbot.rb` and modify the `MODEL_NAME` constant:

```ruby
MODEL_NAME = 'llama3.2'  # Change to: mistral, phi, tinyllama, etc.
```

### Update Personal Information

Edit `personal_data.json` with your real data:
- Name, age, occupation
- Education and skills
- Work experience
- Hobbies and interests
- Contact information
- Fun facts about yourself

### Adjust AI Behavior

In `chatbot.rb`, modify the options:

```ruby
options: {
  temperature: 0.7,  # Higher = more creative (0-1)
  top_p: 0.9         # Higher = more diverse responses
}
```

## Available Models

| Model | Size | Speed | Quality | Command |
|-------|------|-------|---------|---------|
| llama3.2 | ~2GB | Medium | Excellent | `ollama pull llama3.2` |
| mistral | ~4GB | Medium | Excellent | `ollama pull mistral` |
| phi | ~2GB | Fast | Good | `ollama pull phi` |
| tinyllama | 637MB | Very Fast | Decent | `ollama pull tinyllama` |

## Troubleshooting

### "Cannot connect to Ollama"
- Make sure Ollama is running: `ollama serve`
- Check if it's accessible: `curl http://localhost:11434`

### "Model not found"
- Pull the model first: `ollama pull llama3.2`
- Check available models: `ollama list`

### Slow responses
- Try a smaller model like `tinyllama` or `phi`
- Reduce conversation history in code
- Close other heavy applications

### Poor quality answers
- Try a larger model like `mistral` or `llama3.2`
- Increase temperature in the code
- Provide more detailed information in `personal_data.json`

## Privacy & Security

✅ All data stays on your machine  
✅ No internet connection required (after model download)  
✅ No API keys or cloud services  
✅ Complete control over your data  

## License

MIT License - Feel free to modify and use as you wish!

## Project Structure

```
my_personal_chatbot/
├── chatbot.rb              # CLI version
├── web_chatbot.rb          # Web server
├── personal_data.json      # Your personal information
├── config.ru              # Rack configuration
├── start.sh               # Quick start script
├── Gemfile                # Ruby dependencies
├── views/
│   └── index.erb          # HTML template
├── public/
│   ├── css/
│   │   └── style.css      # Styles
│   └── js/
│       └── app.js         # Frontend logic
├── README.md              # Full documentation
└── QUICKSTART.md          # Quick setup guide
```

## Technology Stack

- **Backend:** Ruby + Sinatra
- **Frontend:** Vanilla JavaScript + CSS3
- **AI Model:** Ollama (Llama 3.2)
- **Web Server:** Puma
- **Session Management:** Built-in Sinatra sessions

## Resources

- [Ollama Documentation](https://github.com/ollama/ollama)
- [Available Models](https://ollama.ai/library)
- [Ollama API Reference](https://github.com/ollama/ollama/blob/main/docs/api.md)
- [Sinatra Documentation](http://sinatrarb.com/)
