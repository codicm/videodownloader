# React Components Documentation

## Overview

This document provides detailed information about the React components used in the YouTube Downloader frontend application.

## Table of Contents

1. [App](#app)
2. [VideoInfo](#videoinfo)
3. [QualitySelector](#qualityselector)
4. [DownloadProgress](#downloadprogress)
5. [ErrorMessage](#errormessage)
6. [SuccessMessage](#successmessage)

## App

**File:** `src/App.js`

The main application component that orchestrates the entire download workflow.

### Features

- URL input and validation
- Video information fetching
- Download initiation and management
- Status polling for download progress
- File download triggering
- Error and success messaging

### State Management

```javascript
const [url, setUrl] = useState(""); // YouTube URL input
const [videoInfo, setVideoInfo] = useState(null); // Fetched video metadata
const [loading, setLoading] = useState(false); // Loading state
const [error, setError] = useState(null); // Error messages
const [selectedFormat, setSelectedFormat] = useState("video"); // video/audio
const [selectedQuality, setSelectedQuality] = useState("720p"); // 360p/480p/720p/1080p
const [downloadId, setDownloadId] = useState(null); // Current download ID
const [downloadStatus, setDownloadStatus] = useState(null); // Current status
const [success, setSuccess] = useState(null); // Success messages
```

### Key Functions

#### handleFetchVideoInfo(e)

Fetches metadata from YouTube URL.

- Validates URL format
- Calls API `/video/info`
- Updates videoInfo state
- Handles errors gracefully

#### handleDownload()

Initiates video download.

- Calls API `/video/download`
- Starts polling for status updates
- Triggers file download on completion
- Polls every 2 seconds

#### handleReset()

Resets application to initial state.

- Clears all state
- Allows new download

### Props

None - standalone component

### Example Usage

```javascript
import App from "./App";

function Root() {
  return <App />;
}
```

---

## VideoInfo

**File:** `src/components/VideoInfo.js`

Displays extracted video metadata in a clean, organized format.

### Props

```javascript
{
  video: {
    id: string,              // YouTube video ID
    title: string,           // Video title
    duration: number,        // Duration in seconds
    thumbnail: string,       // URL to thumbnail image
    uploader: string,        // Channel name
    view_count: number,      // Total views
    like_count: number,      // Total likes
    formats: Array           // Available formats
  }
}
```

### Features

- Displays thumbnail image
- Shows video title and uploader
- Calculates and displays formatted duration
- Shows view count and like count
- Responsive grid layout

### Utility Functions

#### formatDuration(seconds)

Converts seconds to readable format (h:mm:ss).

```javascript
formatDuration(213); // "3m 33s"
formatDuration(3665); // "1h 1m 5s"
```

#### formatViewCount(count)

Formats large numbers with K/M suffix.

```javascript
formatViewCount(1230000000); // "1230.0M views"
formatViewCount(150000); // "150.0K views"
```

### Example Usage

```javascript
<VideoInfo video={videoInfo} />
```

### Styling

Uses Tailwind CSS classes:

- `rounded-lg` - Rounded corners
- `shadow-md` - Box shadow
- `grid grid-cols-3 gap-4` - Three-column grid

---

## QualitySelector

**File:** `src/components/QualitySelector.js`

Button group for selecting video quality.

### Props

```javascript
{
  selectedQuality: string,          // Currently selected quality
  onQualityChange: function,        // Callback when quality changes
  qualityOptions: Array[{
    value: string,                  // Quality value (360p, 480p, etc)
    label: string                   // Display label
  }]
}
```

### Features

- Interactive button grid
- Visual feedback for selected quality
- Responsive design
- Hover effects

### Example Usage

```javascript
<QualitySelector
  selectedQuality={selectedQuality}
  onQualityChange={setSelectedQuality}
  qualityOptions={[
    { value: "360p", label: "360p" },
    { value: "480p", label: "480p" },
    { value: "720p", label: "720p (Recommended)" },
    { value: "1080p", label: "1080p" },
  ]}
/>
```

### Styling

- Selected: `bg-indigo-600 text-white`
- Unselected: `bg-gray-100 text-gray-700`
- Hover: `hover:bg-gray-200`

---

## DownloadProgress

**File:** `src/components/DownloadProgress.js`

Displays download progress and status information.

### Props

```javascript
{
  status: string,      // Current status (processing/downloading/completed/failed)
  videoTitle: string   // Title of the video being downloaded
}
```

### Status Values

- `processing` - Download is being prepared (33% progress)
- `downloading` - Download in progress (66% progress)
- `completed` - Download finished (100% progress)
- `failed` - Download failed (error state)

### Features

- Animated progress bar
- Status text with icon
- Color coding (blue: processing, green: completed, red: failed)
- Loading spinner for in-progress states
- Success/error messages

### Example Usage

```javascript
<DownloadProgress status={downloadStatus} videoTitle={videoInfo.title} />
```

### Styling

- Progress bar: Animates color based on status
- Spinner: CSS animation `spin` (1s linear infinite)
- Icons: Unicode emoji characters

---

## ErrorMessage

**File:** `src/components/ErrorMessage.js`

Displays error notifications with auto-dismiss.

### Props

```javascript
{
  message: string,      // Error message to display
  onClose: function    // Callback when message is dismissed
}
```

### Features

- Red themed alert box
- Auto-dismisses after 5 seconds
- Close button for manual dismissal
- Fade-in animation
- Clear visual hierarchy

### Example Usage

```javascript
{
  error && <ErrorMessage message={error} onClose={() => setError(null)} />;
}
```

### Styling

- Background: `bg-red-50`
- Border: `border-l-4 border-red-600`
- Text: `text-red-800`
- Icon: ⚠️ warning emoji

---

## SuccessMessage

**File:** `src/components/SuccessMessage.js`

Displays success notifications with auto-dismiss.

### Props

```javascript
{
  message: string,      // Success message to display
  onClose: function    // Callback when message is dismissed
}
```

### Features

- Green themed alert box
- Auto-dismisses after 5 seconds
- Close button for manual dismissal
- Fade-in animation
- Consistent with ErrorMessage design

### Example Usage

```javascript
{
  success && (
    <SuccessMessage message={success} onClose={() => setSuccess(null)} />
  );
}
```

### Styling

- Background: `bg-green-50`
- Border: `border-l-4 border-green-600`
- Text: `text-green-800`
- Icon: ✓ checkmark emoji

---

## API Service Integration

**File:** `src/services/api.js`

Provides HTTP client for communicating with backend API.

### Functions

```javascript
// Get video information
getVideoInfo(url: string) => Promise<Object>

// Initiate download
downloadVideo(url: string, format: string, quality: string) => Promise<Object>

// Check download status
getDownloadStatus(downloadId: string) => Promise<Object>

// Trigger file download
downloadFile(downloadId: string) => void
```

### Configuration

Base URL from environment variable:

```javascript
const API_BASE_URL =
  process.env.REACT_APP_API_URL || "http://localhost:4000/api";
```

Set in `.env`:

```env
REACT_APP_API_URL=http://localhost:4000/api
```

---

## Styling System

### Tailwind CSS

The application uses Tailwind CSS for styling. Key color scheme:

- **Primary:** Indigo (600)
- **Success:** Green (600)
- **Error:** Red (600)
- **Background:** White with gradient backdrop
- **Text:** Gray (700-800)

### Animations

```css
.fade-in {
  animation: fadeIn 0.3s ease-in;
}
.spin {
  animation: spin 1s linear infinite;
}
.pulse {
  animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
}
```

### Responsive Design

- Mobile-first approach
- Breakpoints: sm (640px), md (768px), lg (1024px), xl (1280px)
- Max width container: 512px (max-w-lg)
- Padding: 1rem (p-4) on all screens

---

## State Flow Diagram

```
┌─────────────────────┐
│    App Component    │
└──────────┬──────────┘
           │
     ┌─────┴──────┐
     │             │
     ▼             ▼
┌─────────────────────┐  ┌──────────────────┐
│  URL Input Form     │  │  Error Messages  │
└─────────────────────┘  └──────────────────┘
     │
     │ Fetch Video Info
     ▼
┌─────────────────────┐
│   VideoInfo         │
│   + QualitySelect   │
└──────────┬──────────┘
           │
     ┌─────┴──────┐
     │             │
     ▼             ▼
┌─────────────────────┐  ┌──────────────────┐
│ Download Progress   │  │ Success Messages │
└─────────────────────┘  └──────────────────┘
```

---

## Performance Considerations

1. **Memoization**: Components use `useCallback` to prevent unnecessary re-renders
2. **Status Polling**: Polls every 2 seconds with cleanup after 30 minutes
3. **Message Auto-Dismiss**: Prevents memory leaks with automatic cleanup timers
4. **Image Loading**: Thumbnails are loaded from CDN URLs

---

## Accessibility

- Semantic HTML elements (button, form, input)
- Clear label text for all inputs
- Color not the only indicator of status (uses icons)
- Keyboard navigation support
- Loading states prevent accidental double-clicks

---

## Browser Support

- Chrome/Edge 90+
- Firefox 88+
- Safari 14+
- Mobile browsers (iOS Safari, Chrome Mobile)

---

## Common Issues and Solutions

### Issue: Component not rendering

**Solution**: Check if parent component is providing required props

### Issue: Styling not applied

**Solution**: Ensure Tailwind CSS is properly configured in `tailwind.config.js`

### Issue: API calls failing

**Solution**: Verify backend is running and `REACT_APP_API_URL` is correct

### Issue: Auto-dismiss not working

**Solution**: Check browser console for timer-related errors
