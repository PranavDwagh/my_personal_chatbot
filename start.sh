#!/bin/bash

echo "🤖 Starting Personal AI Chatbot Web UI..."
echo ""

# Check if Ollama is running
if ! curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo "⚠️  Warning: Ollama is not running!"
    echo ""
    echo "Please start Ollama in another terminal:"
    echo "  ollama serve"
    echo ""
    echo "And make sure you have pulled the model:"
    echo "  ollama pull llama3.2"
    echo ""
    read -p "Press Enter when Ollama is ready, or Ctrl+C to exit..."
fi

echo "✓ Ollama is running"
echo ""
echo "🚀 Starting web server..."
echo ""
echo "  Open your browser to: http://localhost:4567"
echo ""
echo "  Press Ctrl+C to stop the server"
echo ""

ruby web_chatbot.rb
