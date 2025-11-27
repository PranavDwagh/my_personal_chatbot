// DOM Elements
const chatForm = document.getElementById('chatForm');
const messageInput = document.getElementById('messageInput');
const sendBtn = document.getElementById('sendBtn');
const chatMessages = document.getElementById('chatMessages');
const clearBtn = document.getElementById('clearBtn');
const typingIndicator = document.getElementById('typingIndicator');
const statusElement = document.getElementById('status');

// Check Ollama connection on load
async function checkHealth() {
    try {
        const response = await fetch('/health');
        const data = await response.json();
        
        if (data.status === 'ok') {
            statusElement.textContent = 'Online';
            statusElement.className = 'connected';
        } else {
            statusElement.textContent = 'Ollama not connected';
            statusElement.className = 'disconnected';
            showError('Ollama is not running. Please start it with: ollama serve');
        }
    } catch (error) {
        statusElement.textContent = 'Server error';
        statusElement.className = 'disconnected';
    }
}

// Initialize
checkHealth();

// Handle form submission
chatForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    const message = messageInput.value.trim();
    
    if (!message) return;
    
    // Add user message
    addMessage(message, 'user');
    messageInput.value = '';
    
    // Disable input while processing
    sendBtn.disabled = true;
    messageInput.disabled = true;
    typingIndicator.classList.add('active');
    
    // Hide welcome message if present
    const welcomeMsg = document.querySelector('.welcome-message');
    if (welcomeMsg) {
        welcomeMsg.style.display = 'none';
    }
    
    try {
        const response = await fetch('/chat', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ message })
        });
        
        const data = await response.json();
        
        if (data.error) {
            showError(data.error);
        } else {
            addMessage(data.response, 'bot');
        }
    } catch (error) {
        showError('Failed to send message. Please try again.');
    } finally {
        sendBtn.disabled = false;
        messageInput.disabled = false;
        typingIndicator.classList.remove('active');
        messageInput.focus();
    }
});

// Add message to chat
function addMessage(text, sender) {
    const messageDiv = document.createElement('div');
    messageDiv.className = `message ${sender}`;
    
    const avatar = document.createElement('div');
    avatar.className = 'message-avatar';
    
    if (sender === 'user') {
        avatar.innerHTML = `
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/>
            </svg>
        `;
    } else {
        avatar.innerHTML = `
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                <path d="M20 9V7c0-1.1-.9-2-2-2h-3c0-1.66-1.34-3-3-3S9 3.34 9 5H6c-1.1 0-2 .9-2 2v2c-1.66 0-3 1.34-3 3s1.34 3 3 3v4c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2v-4c1.66 0 3-1.34 3-3s-1.34-3-3-3zM7.5 11.5c0-.83.67-1.5 1.5-1.5s1.5.67 1.5 1.5S9.83 13 9 13s-1.5-.67-1.5-1.5zM16 17H8v-2h8v2zm-1-4c-.83 0-1.5-.67-1.5-1.5S14.17 10 15 10s1.5.67 1.5 1.5S15.83 13 15 13z"/>
            </svg>
        `;
    }
    
    const content = document.createElement('div');
    content.className = 'message-content';
    content.textContent = text;
    
    messageDiv.appendChild(avatar);
    messageDiv.appendChild(content);
    chatMessages.appendChild(messageDiv);
    
    // Scroll to bottom
    chatMessages.scrollTop = chatMessages.scrollHeight;
}

// Show error
function showError(message) {
    const errorDiv = document.createElement('div');
    errorDiv.className = 'error-message';
    errorDiv.textContent = message;
    chatMessages.appendChild(errorDiv);
    chatMessages.scrollTop = chatMessages.scrollHeight;
    
    setTimeout(() => {
        errorDiv.remove();
    }, 5000);
}

// Clear conversation
clearBtn.addEventListener('click', async () => {
    if (!confirm('Clear conversation history?')) return;
    
    try {
        await fetch('/clear', { method: 'POST' });
        chatMessages.innerHTML = `
            <div class="welcome-message">
                <div class="welcome-icon">👋</div>
                <h2>Welcome! I'm your Personal AI Assistant</h2>
                <p>Ask me anything about my background, skills, experience, or interests!</p>
                <div class="suggestions">
                    <button class="suggestion-btn" data-message="What's your name?">What's your name?</button>
                    <button class="suggestion-btn" data-message="Tell me about your work experience">Your work experience</button>
                    <button class="suggestion-btn" data-message="What are your hobbies?">Your hobbies</button>
                    <button class="suggestion-btn" data-message="What skills do you have?">Your skills</button>
                </div>
            </div>
        `;
        attachSuggestionListeners();
    } catch (error) {
        showError('Failed to clear conversation.');
    }
});

// Handle suggestion buttons
function attachSuggestionListeners() {
    document.querySelectorAll('.suggestion-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            messageInput.value = btn.dataset.message;
            chatForm.dispatchEvent(new Event('submit'));
        });
    });
}

attachSuggestionListeners();

// Auto-focus input
messageInput.focus();
