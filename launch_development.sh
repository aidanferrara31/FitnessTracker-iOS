#!/bin/bash

echo "🏋️‍♂️ Launching FitnessTracker Development Environment"

# Check if Xcode is running
if pgrep -x "Xcode" > /dev/null; then
    echo "✅ Xcode is already running"
else
    echo "🚀 Starting Xcode..."
    open FitnessTracker.xcodeproj
fi

# Optional: Start AI backend if available
if command -v ollama &> /dev/null; then
    echo "🧠 AI backend (Ollama) available"
    echo "To start AI services: ollama serve"
else
    echo "ℹ️  AI backend not installed - app will use demo responses"
    echo "To install: curl -fsSL https://ollama.ai/install.sh | sh"
fi

echo ""
echo "🎯 Development Tips:"
echo "- Use iPhone 15 Pro simulator for testing"
echo "- Enable SwiftUI previews for rapid UI development"
echo "- Check Console app for debug logs"
echo "- Test on different screen sizes"
echo ""
echo "Happy coding! 🚀"
