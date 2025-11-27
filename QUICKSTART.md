# 🚀 Quick Start Guide

Get your chatbot running in 3 simple steps!

## Step 1: Install Dependencies

```bash
bundle install
```

## Step 2: Setup Ollama

### Install Ollama (if not already installed)
```bash
brew install ollama
```

### Start Ollama (in a separate terminal)
```bash
ollama serve
```

### Pull the AI model (first time only)
```bash
ollama pull llama3.2
```

## Step 3: Run the Chatbot

### Web UI (Recommended) 🌐
```bash
./start.sh
# or
ruby web_chatbot.rb
```

Then open: **http://localhost:4567**

### Command Line Interface 💻
```bash
ruby chatbot.rb
```

## 🎨 What You'll See

The web UI features:
- ✨ Beautiful dark theme with gradient background
- 💬 Smooth chat animations
- 🎯 Quick suggestion buttons to get started
- 📱 Mobile-responsive design
- 🔄 Clear conversation history button

## 📝 Customize Your Data

Edit `personal_data.json` with your real information:

```json
{
  "name": "Your Name",
  "occupation": "Your Job",
  "skills": ["Skill1", "Skill2"],
  ...
}
```

The chatbot will automatically use your updated information!

## ❓ Troubleshooting

**Ollama not connecting?**
```bash
# Check if Ollama is running
curl http://localhost:11434

# Start it if not running
ollama serve
```

**Model not found?**
```bash
# Pull the model
ollama pull llama3.2

# Check available models
ollama list
```

**Gems not installing?**
```bash
# Make sure you have bundler
gem install bundler

# Try again
bundle install
```

## 🎉 You're Ready!

Ask your chatbot questions like:
- "What's your name?"
- "Tell me about your work experience"
- "What are your skills?"
- "Share a fun fact about yourself"

Enjoy! 🤖
