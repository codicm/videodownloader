# YouTube Downloader - Full Stack Application

A high-performance, modern web application for downloading YouTube videos with an Elixir/Phoenix backend and React frontend.

## 🚀 Features

### Backend (Elixir/Phoenix)

- ✅ **Video Metadata Extraction** - Extract title, thumbnail, duration, view count, likes
- ✅ **Multiple Quality Options** - Download in 360p, 480p, 720p, or 1080p
- ✅ **Audio-Only Downloads** - Extract audio as MP3/M4A format
- ✅ **Concurrent Download Handling** - Use Elixir's lightweight processes for multiple simultaneous downloads
- ✅ **Efficient Streaming** - Stream large files with minimal memory footprint
- ✅ **Rate Limiting** - Prevent abuse with configurable rate limiting per IP
- ✅ **Automatic File Cleanup** - Delete downloaded files after configurable retention period
- ✅ **CORS Support** - Secure cross-origin requests from frontend

### Frontend (React)

- ✅ **Clean, Modern UI** - Beautiful gradient design with Tailwind CSS
- ✅ **URL Validation** - Real-time feedback on YouTube URL format
- ✅ **Video Preview** - Display thumbnail, title, duration, and view count
- ✅ **Format Selection** - Choose between video and audio downloads
- ✅ **Quality Selector** - Select preferred video quality before download
- ✅ **Live Progress Updates** - Real-time download status with animated indicators
- ✅ **Error Handling** - Clear, user-friendly error messages
- ✅ **Responsive Design** - Works seamlessly on desktop and mobile
- ✅ **Auto-Download** - Automatic browser download when file is ready

## ⚙️ Technology Stack

### Backend

- **Elixir 1.15+**
- **Phoenix 1.8.3** - Web framework
- **yt-dlp** - YouTube extraction tool
- **HTTPoison** - HTTP client
- **UUID** - Unique identifier generation
- **Timex** - DateTime handling

### Frontend

- **React 18+** - UI library
- **Axios** - HTTP client
- **Tailwind CSS** - Utility-first CSS framework

### DevOps

- **Docker** - Containerization (optional)
- **Erlang 26+** - BEAM VM

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

```bash
# Elixir & Erlang
brew install elixir  # macOS

# Node.js & npm
brew install node    # macOS

# yt-dlp (YouTube extraction)
pip install yt-dlp
# or
brew install yt-dlp  # macOS

# FFmpeg (for audio conversion)
brew install ffmpeg  # macOS
```

### Linux Installation

```bash
# Ubuntu/Debian
sudo apt-get install elixir erlang node npm yt-dlp ffmpeg

# Fedora
sudo dnf install elixir erlang nodejs yt-dlp ffmpeg
```

## 🛠️ Installation & Setup

### 1. Backend Setup

```bash
cd youtube-downloader

# Install dependencies
mix deps.get

# Create downloads directory
mkdir -p downloads
```

### 2. Frontend Setup

```bash
cd frontend

# Install dependencies
npm install
```

## 🚀 Running the Application

### Start the Backend

```bash
cd youtube-downloader

# Development mode with hot reload
mix phx.server

# The API will be available at http://localhost:4000
```

### Start the Frontend (in a new terminal)

```bash
cd youtube-downloader/frontend

# Development mode
npm start

# The application will open at http://localhost:3000
```

## 📚 API Documentation

### Base URL

`http://localhost:4000/api`

### Endpoints

#### 1. Get Video Information

Extracts metadata from a YouTube URL without downloading.

**Request:**

```http
POST /api/video/info
Content-Type: application/json

{
  "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
}
```

**Response (Success):**

```json
{
  "success": true,
  "data": {
    "id": "dQw4w9WgXcQ",
    "title": "Rick Astley - Never Gonna Give You Up",
    "duration": 213,
    "thumbnail": "https://i.ytimg.com/vi/...",
    "uploader": "Rick Astley",
    "view_count": 1230000000,
    "like_count": 12000000
  }
}
```

#### 2. Initiate Download

Starts a video download with specified quality and format.

**Request:**

```http
POST /api/video/download
Content-Type: application/json

{
  "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
  "format": "video",
  "quality": "720p"
}
```

**Parameters:**

- `url` (string, required) - YouTube video URL
- `format` (string, required) - "video" or "audio"
- `quality` (string, required) - "360p", "480p", "720p", or "1080p"

**Response:**

```json
{
  "success": true,
  "download_id": "550e8400-e29b-41d4-a716-446655440000",
  "message": "Download initiated"
}
```

#### 3. Check Download Status

Get the current status of a download.

**Request:**

```http
GET /api/video/status/{download_id}
```

**Response:**

```json
{
  "success": true,
  "status": {
    "status": "completed",
    "file_path": "./downloads/550e8400.mp4",
    "file_size": 45000000
  }
}
```

#### 4. Download File

Stream the downloaded file to the user's browser.

**Request:**

```http
GET /api/download/{download_id}
```

## 🔧 Configuration

### Environment Variables

Create a `.env` file:

```env
PORT=4000
MIX_ENV=dev
DOWNLOAD_DIR=./downloads
MAX_CONCURRENT_DOWNLOADS=5
FILE_RETENTION_SECONDS=3600
MAX_FILE_SIZE_BYTES=2147483648
RATE_LIMIT_REQUESTS=5
RATE_LIMIT_WINDOW_SECONDS=60
FRONTEND_URL=http://localhost:3000
YTDLP_COMMAND=yt-dlp
FFMPEG_COMMAND=ffmpeg
LOG_LEVEL=info
```

## 🔒 Security Considerations

1. **URL Validation** - Only YouTube URLs are processed
2. **Rate Limiting** - Max 5 requests per minute per IP
3. **File Size Limits** - Maximum 2GB per download
4. **CORS Configuration** - Limited to frontend URL
5. **File Cleanup** - Automatic deletion after 1 hour

## 📝 Legal Notice

**⚠️ Important Disclaimer**

This tool is designed for personal use only. When using this application, ensure that:

1. You have the legal right to download the content
2. You respect copyright laws in your jurisdiction
3. You comply with YouTube's Terms of Service
4. You do not distribute copyrighted content without permission

## 🎯 Future Enhancements

- [ ] Playlist download support
- [ ] Batch URL processing
- [ ] Download history (persistent storage)
- [ ] WebSocket for real-time progress updates
- [ ] User authentication and history tracking
- [ ] Admin dashboard for monitoring

---

**Made with ❤️ for YouTube lovers**
