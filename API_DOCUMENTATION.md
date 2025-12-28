# YouTube Downloader API Documentation

## Overview

The YouTube Downloader API provides endpoints for extracting video metadata and initiating downloads from YouTube. The API is built with Elixir/Phoenix and follows REST principles.

## Base URL

```
Development: http://localhost:4000/api
Production: https://api.yourdomain.com/api
```

## Authentication

Currently, the API does not require authentication. Rate limiting is applied per IP address to prevent abuse.

## Rate Limiting

- **Limit:** 5 requests per minute per IP address
- **Headers:**
  - `X-RateLimit-Limit: 5`
  - `X-RateLimit-Remaining: 4`
  - `X-RateLimit-Reset: 1704067260`

## Response Format

All responses are in JSON format with the following structure:

### Success Response

```json
{
  "success": true,
  "data": {
    /* response data */
  }
}
```

### Error Response

```json
{
  "success": false,
  "error": "Error message describing what went wrong"
}
```

## Error Codes

| Code | Status                | Description                             |
| ---- | --------------------- | --------------------------------------- |
| 400  | Bad Request           | Invalid parameters or malformed request |
| 404  | Not Found             | Resource not found                      |
| 429  | Too Many Requests     | Rate limit exceeded                     |
| 500  | Internal Server Error | Server error                            |

## Endpoints

### 1. Extract Video Information

Extract metadata from a YouTube URL without downloading.

**Endpoint:** `POST /api/video/info`

**Headers:**

```
Content-Type: application/json
```

**Request Body:**

```json
{
  "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
}
```

**URL Formats Supported:**

- `https://www.youtube.com/watch?v=VIDEO_ID`
- `https://youtu.be/VIDEO_ID`
- `https://www.youtube.com/playlist?list=PLAYLIST_ID`

**Response (200 OK):**

```json
{
  "success": true,
  "data": {
    "id": "dQw4w9WgXcQ",
    "title": "Rick Astley - Never Gonna Give You Up",
    "duration": 213,
    "thumbnail": "https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg",
    "uploader": "Rick Astley",
    "view_count": 1230000000,
    "like_count": 12000000,
    "formats": [
      {
        "format_id": "18",
        "format_note": "360p",
        "ext": "mp4",
        "width": 640,
        "height": 360,
        "filesize": 15000000
      },
      {
        "format_id": "22",
        "format_note": "720p",
        "ext": "mp4",
        "width": 1280,
        "height": 720,
        "filesize": 45000000
      }
    ]
  }
}
```

**Response Fields:**

- `id` (string) - YouTube video ID
- `title` (string) - Video title
- `duration` (integer) - Duration in seconds
- `thumbnail` (string) - URL to video thumbnail
- `uploader` (string) - Channel name
- `view_count` (integer) - Total video views
- `like_count` (integer) - Total likes
- `formats` (array) - Available format options

**Error Responses:**

400 Bad Request - Missing URL:

```json
{
  "success": false,
  "error": "URL parameter is required"
}
```

400 Bad Request - Invalid URL:

```json
{
  "success": false,
  "error": "Invalid YouTube URL format"
}
```

### 2. Initiate Download

Start downloading a YouTube video with specified format and quality.

**Endpoint:** `POST /api/video/download`

**Headers:**

```
Content-Type: application/json
```

**Request Body:**

```json
{
  "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
  "format": "video",
  "quality": "720p"
}
```

**Parameters:**

- `url` (string, required) - YouTube video URL
- `format` (string, required) - Download format
  - `video` - Download as MP4 video file
  - `audio` - Download as M4A audio file
- `quality` (string, required, video only) - Video quality
  - `360p` - 640x360 resolution
  - `480p` - 854x480 resolution
  - `720p` - 1280x720 resolution (recommended)
  - `1080p` - 1920x1080 resolution

**Response (200 OK):**

```json
{
  "success": true,
  "download_id": "550e8400-e29b-41d4-a716-446655440000",
  "message": "Download initiated"
}
```

**Response Fields:**

- `download_id` (string) - Unique download identifier (use for status checks and file download)
- `message` (string) - Status message

**Usage Notes:**

- Save the `download_id` to check download status or retrieve the file
- Downloads typically complete within seconds to minutes depending on file size and connection speed
- After download completion, the file will be available for 1 hour (configurable)

**Error Responses:**

400 Bad Request - Missing parameters:

```json
{
  "success": false,
  "error": "url, format, and quality parameters are required"
}
```

400 Bad Request - Rate limit exceeded:

```json
{
  "success": false,
  "error": "Rate limit exceeded. Maximum 5 downloads per minute allowed."
}
```

### 3. Check Download Status

Get the current status of a download by ID.

**Endpoint:** `GET /api/video/status/{id}`

**Path Parameters:**

- `id` (string, required) - Download ID from the download response

**Response (200 OK) - Processing:**

```json
{
  "success": true,
  "status": {
    "status": "processing",
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "format": "video",
    "quality": "720p",
    "started_at": 1704067200
  }
}
```

**Response (200 OK) - Completed:**

```json
{
  "success": true,
  "status": {
    "status": "completed",
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "format": "video",
    "quality": "720p",
    "file_path": "./downloads/550e8400-e29b-41d4-a716-446655440000.mp4",
    "file_size": 45000000,
    "started_at": 1704067200,
    "completed_at": 1704067350
  }
}
```

**Response (200 OK) - Failed:**

```json
{
  "success": true,
  "status": {
    "status": "failed",
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "format": "video",
    "quality": "720p",
    "error": "Video is age-restricted and cannot be downloaded"
  }
}
```

**Status Values:**

- `processing` - Download is being prepared
- `downloading` - Download in progress
- `completed` - Download finished successfully
- `failed` - Download failed (check error field)

**Error Responses:**

404 Not Found - Invalid download ID:

```json
{
  "success": false,
  "error": "Download not found"
}
```

### 4. Download File

Stream the downloaded file to the user's browser.

**Endpoint:** `GET /api/download/{id}`

**Path Parameters:**

- `id` (string, required) - Download ID from the download response

**Response (200 OK):**

- Binary file content
- `Content-Type: application/octet-stream`
- `Content-Disposition: attachment; filename="downloaded_video.mp4"`

**Usage Notes:**

- This endpoint triggers a download in the browser
- The file must first be downloaded (check status until "completed")
- Files expire after the configured retention period (default: 1 hour)

**Error Responses:**

404 Not Found - File not found:

```json
{
  "success": false,
  "error": "File not found"
}
```

404 Not Found - Invalid download ID:

```json
{
  "success": false,
  "error": "Download not found"
}
```

## Complete Workflow Example

### 1. Get Video Information

```bash
curl -X POST http://localhost:4000/api/video/info \
  -H "Content-Type: application/json" \
  -d '{"url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"}'
```

### 2. Initiate Download

```bash
curl -X POST http://localhost:4000/api/video/download \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "format": "video",
    "quality": "720p"
  }'
```

Response: `{"success": true, "download_id": "550e8400-e29b-41d4-a716-446655440000"}`

### 3. Poll Download Status

```bash
curl http://localhost:4000/api/video/status/550e8400-e29b-41d4-a716-446655440000
```

Repeat until status is "completed"

### 4. Download File

```bash
curl http://localhost:4000/api/download/550e8400-e29b-41d4-a716-446655440000 \
  -o video.mp4
```

## Supported Videos

- ✅ Public videos
- ✅ Unlisted videos
- ✅ Most private videos (if you have access)
- ❌ Age-restricted videos (without login)
- ❌ Geographically restricted videos
- ❌ Copyrighted content (if blocked in your region)

## Limitations

- **Max File Size:** 2GB per download
- **Concurrent Downloads:** 5 per server instance
- **Rate Limit:** 5 requests per minute per IP
- **File Retention:** 1 hour after download completion
- **Video Duration:** No maximum, but larger videos take longer

## Best Practices

1. **Always check format support** - Get video info first to see available formats
2. **Use recommended quality** - 720p is typically a good balance
3. **Handle rate limits gracefully** - Implement exponential backoff for retries
4. **Poll status periodically** - Check every 2-5 seconds for updates
5. **Clean up after use** - Delete files on your client after downloading
6. **Respect YouTube ToS** - Only download content you have rights to

## Troubleshooting

### "Invalid YouTube URL format"

- Ensure URL is from youtube.com or youtu.be domain
- URL must contain a valid video ID
- Try: `https://www.youtube.com/watch?v=VIDEO_ID`

### "Video not found" or timeout

- Video may be deleted or private
- Check if video exists in your browser first
- Try with a different video

### "Rate limit exceeded"

- Wait at least 1 minute before retrying
- Implement exponential backoff (1s, 2s, 4s, 8s...)
- Use a queue system for batch operations

### Download stuck on "processing"

- Check server logs for errors
- Verify yt-dlp is properly installed
- Ensure sufficient disk space

## Support

For API issues or feature requests, please contact support or open an issue on the project repository.
