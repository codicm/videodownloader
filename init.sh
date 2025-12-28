#!/bin/bash

# YouTube Downloader - Complete Setup Guide
# This script helps you get started with the YouTube Downloader application

set -e

echo "🚀 YouTube Downloader - Initialization Script"
echo "=============================================="
echo ""

# Check prerequisites
echo "📋 Checking prerequisites..."

command -v elixir >/dev/null 2>&1 || { echo "❌ Elixir not found. Please install it."; exit 1; }
command -v node >/dev/null 2>&1 || { echo "❌ Node.js not found. Please install it."; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "❌ npm not found. Please install it."; exit 1; }
command -v yt-dlp >/dev/null 2>&1 || { echo "⚠️  yt-dlp not found. Please install it: pip install yt-dlp"; }
command -v ffmpeg >/dev/null 2>&1 || { echo "⚠️  FFmpeg not found. Please install it: brew install ffmpeg"; }

echo "✅ Prerequisites check complete"
echo ""

# Install backend dependencies
echo "📦 Installing backend dependencies..."
cd /Users/sandraluwedde/Documents/mypyprojects/elixir/ydownload
mix deps.get

# Install frontend dependencies
echo "📦 Installing frontend dependencies..."
cd frontend
npm install
cd ..

# Create downloads directory
echo "📁 Creating downloads directory..."
mkdir -p downloads

echo ""
echo "✅ Installation complete!"
echo ""
echo "📚 Next steps:"
echo "1. Start backend: cd /Users/sandraluwedde/Documents/mypyprojects/elixir/ydownload && mix phx.server"
echo "2. Start frontend: cd /Users/sandraluwedde/Documents/mypyprojects/elixir/ydownload/frontend && npm start"
echo "3. Open browser: http://localhost:3000"
echo ""
echo "📖 Read documentation in:"
echo "   - QUICKSTART.md (5-minute setup)"
echo "   - README.md (full documentation)"
echo "   - API_DOCUMENTATION.md (API reference)"
echo ""
