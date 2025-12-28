# Quick Start Guide

Get the YouTube Downloader running in 5 minutes!

## Prerequisites

Ensure you have installed:

- **Elixir** 1.15+ and **Erlang** 26+ ([Install](https://elixir-lang.org/install.html))
- **Node.js** 18+ and **npm** ([Install](https://nodejs.org/))
- **yt-dlp** ([Install](https://github.com/yt-dlp/yt-dlp#installation))
- **FFmpeg** ([Install](https://ffmpeg.org/download.html))

### Verify Installation

```bash
elixir --version
node --version
npm --version
yt-dlp --version
ffmpeg -version
```

## Step 1: Backend Setup (2 minutes)

```bash
# Navigate to project root
cd youtube-downloader

# Install Elixir dependencies
mix deps.get

# Start backend server
mix phx.server
```

✅ **Backend running at:** `http://localhost:4000`

You should see:

```
[info] Running YdownloadWeb.Endpoint with Bandit 1.x.x
[info] Access YdownloadWeb.Endpoint at http://localhost:4000
```

## Step 2: Frontend Setup (2 minutes)

Open a **new terminal** and run:

```bash
# Navigate to frontend
cd youtube-downloader/frontend

# Install Node dependencies
npm install

# Start React development server
npm start
```

✅ **Frontend running at:** `http://localhost:3000`

Your browser should automatically open to the application. If not, visit: `http://localhost:3000`

## Step 3: Test the Application (1 minute)

1. **Enter a YouTube URL** in the input field

   - Example: `https://www.youtube.com/watch?v=jNQXAC9IVRw`

2. **Click "Fetch Video Info"**

   - You should see the video thumbnail, title, duration, and view count

3. **Select Quality and Format**

   - Choose between video or audio
   - Select quality (720p recommended)

4. **Click "Download"**
   - Watch the progress bar animate
   - File should download automatically when complete

## 🎉 Success!

You now have a fully functional YouTube downloader!

---

## Troubleshooting

### Backend won't start

**Error:** `Port 4000 is already in use`

```bash
# Find process using port 4000
lsof -i :4000

# Kill the process
kill -9 <PID>

# Try again
mix phx.server
```

**Error:** `Module not found or dependencies not installed`

```bash
# Clean and reinstall
mix deps.get
mix compile
```

### Frontend won't start

**Error:** `Port 3000 is already in use`

```bash
# Use different port
PORT=3001 npm start
```

**Error:** `Module not found`

```bash
# Clear node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

### API connection error

**Error:** `API connection refused`

1. Verify backend is running: `http://localhost:4000`
2. Check `.env` file in frontend directory has correct API URL
3. Check browser console for CORS errors

### yt-dlp command not found

```bash
# macOS
brew install yt-dlp

# Ubuntu/Debian
sudo apt-get install yt-dlp

# Using Python pip
pip install yt-dlp

# Verify installation
which yt-dlp
```

### Video won't download

1. **Check if video is public** - Try the video in your browser first
2. **Verify internet connection** - Download speed affects process
3. **Check disk space** - Ensure at least 1GB free space
4. **Check video duration** - Some videos may have restrictions

---

## Common Workflows

### Download a YouTube Video

```
1. Paste URL → Fetch Video Info
2. Select Format (Video/Audio)
3. Select Quality (720p for video)
4. Click Download
5. Wait for progress bar to complete
6. File automatically downloads
```

### Download Audio Only

```
1. Paste URL → Fetch Video Info
2. Select Format: Audio (M4A)
3. Click Download
4. Wait for completion
5. M4A file downloads automatically
```

### Download Playlist

⚠️ **Currently not supported** - Download one video at a time

---

## Environment Variables

Default values work for development. To customize:

### Backend `.env`

```env
PORT=4000                          # Server port
DOWNLOAD_DIR=./downloads           # Where files save
MAX_CONCURRENT_DOWNLOADS=5         # Max simultaneous downloads
FILE_RETENTION_SECONDS=3600        # Keep files for 1 hour
FRONTEND_URL=http://localhost:3000 # Frontend address
LOG_LEVEL=info                     # Logging level
```

### Frontend `.env`

```env
REACT_APP_API_URL=http://localhost:4000/api
```

---

## Next Steps

After getting it working:

1. **Read Full Documentation** → See `README.md`
2. **API Documentation** → See `API_DOCUMENTATION.md`
3. **Component Documentation** → See `COMPONENTS.md`
4. **Deploy to Production** → See `DEPLOYMENT.md`
5. **Customize Configuration** → Edit `.env` files

---

## File Structure

```
youtube-downloader/
├── lib/                    # Elixir backend code
│   ├── ydownload/         # Core modules
│   └── ydownload_web/     # Web/API layer
├── frontend/              # React frontend
│   ├── src/
│   │   ├── components/    # React components
│   │   ├── services/      # API client
│   │   └── App.js         # Main app
│   ├── public/
│   └── package.json
├── mix.exs               # Backend dependencies
├── .env                  # Environment variables
└── README.md            # Full documentation
```

---

## Useful Commands

### Backend

```bash
# Start server
mix phx.server

# Interactive shell
iex -S mix phx.server

# Run tests
mix test

# Check code
mix compile

# Install new dependency
mix deps.get
```

### Frontend

```bash
# Start dev server
npm start

# Build for production
npm run build

# Run tests
npm test

# Check code
npm run lint
```

---

## Performance Tips

1. **Use 720p quality** - Best balance between size and quality
2. **Download during off-peak hours** - Faster completion
3. **Use audio format for music** - Smaller file size
4. **Check disk space** - Large videos need 500MB+ free space

---

## Legal Notice

⚠️ **Important:** This tool is for personal use only.

- Only download content you have the right to download
- Respect copyright laws and YouTube's Terms of Service
- Do not distribute copyrighted content
- Use downloaded content only as permitted by law

---

## Getting Help

1. **Check error messages** - They're usually descriptive
2. **Read the logs** - Backend logs appear in terminal running `mix phx.server`
3. **Check browser console** - Frontend errors appear here (F12)
4. **Review full documentation** - See README.md and other docs

---

## What's Next?

**Congratulations!** You have a working YouTube downloader. Here are some ideas:

- [ ] Download multiple videos in sequence
- [ ] Download audio from your favorite YouTube music
- [ ] Share with friends (for personal use)
- [ ] Deploy to production (see DEPLOYMENT.md)
- [ ] Contribute improvements to the project

---

**Happy downloading! 🎉**
