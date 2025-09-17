#!/bin/bash

echo "🔍 Checking Development Environment..."
echo ""

# Check macOS version
echo "💻 macOS Version:"
sw_vers
echo ""

# Check Xcode
echo "🛠️  Xcode:"
if command -v xcodebuild &> /dev/null; then
    xcodebuild -version
    echo "✅ Xcode is installed"
else
    echo "❌ Xcode not found"
fi
echo ""

# Check iOS Simulators
echo "📱 Available iOS Simulators:"
xcrun simctl list devices iOS | grep -E "(iPhone|iPad)" | head -5
echo ""

# Check Git
echo "📝 Git:"
if command -v git &> /dev/null; then
    git --version
    echo "✅ Git is available"
else
    echo "❌ Git not found"
fi
echo ""

# Check AI tools (optional)
echo "🧠 AI Tools:"
if command -v ollama &> /dev/null; then
    echo "✅ Ollama is installed"
    ollama list | head -3
else
    echo "ℹ️  Ollama not installed (optional for AI features)"
fi
echo ""

# Check disk space
echo "💾 Storage:"
df -h / | tail -1
echo ""

echo "✅ Environment check complete!"
