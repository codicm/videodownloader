import React, { useState, useCallback } from 'react';
import { getVideoInfo, downloadVideo, getDownloadStatus, downloadFile } from './services/api';
import VideoInfo from './components/VideoInfo';
import QualitySelector from './components/QualitySelector';
import DownloadProgress from './components/DownloadProgress';
import ErrorMessage from './components/ErrorMessage';
import SuccessMessage from './components/SuccessMessage';
import './App.css';

function App() {
  const [url, setUrl] = useState('');
  const [videoInfo, setVideoInfo] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [selectedFormat, setSelectedFormat] = useState('video');
  const [selectedQuality, setSelectedQuality] = useState('720p');
  const [downloadId, setDownloadId] = useState(null);
  const [downloadStatus, setDownloadStatus] = useState(null);
  const [success, setSuccess] = useState(null);

  // Format options
  const formatOptions = [
    { value: 'video', label: 'Video (MP4)' },
    { value: 'audio', label: 'Audio (M4A)' },
  ];

  // Quality options
  const qualityOptions = [
    { value: '360p', label: '360p' },
    { value: '480p', label: '480p' },
    { value: '720p', label: '720p (Recommended)' },
    { value: '1080p', label: '1080p' },
  ];

  const clearMessages = useCallback(() => {
    setError(null);
    setSuccess(null);
  }, []);

  const handleUrlChange = useCallback((e) => {
    setUrl(e.target.value);
    clearMessages();
  }, [clearMessages]);

  const handleFetchVideoInfo = async (e) => {
    e.preventDefault();
    clearMessages();

    if (!url.trim()) {
      setError('Please enter a YouTube URL');
      return;
    }

    setLoading(true);
    try {
      const result = await getVideoInfo(url);
      if (result.success) {
        setVideoInfo(result.data);
      } else {
        setError(result.error || 'Failed to fetch video information');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleDownload = async () => {
    clearMessages();
    setLoading(true);
    try {
      const result = await downloadVideo(url, selectedFormat, selectedQuality);
      if (result.success) {
        setDownloadId(result.download_id);
        setDownloadStatus('processing');
        setSuccess('Download initiated! Preparing your file...');
        
        // Poll for status updates
        const pollInterval = setInterval(async () => {
          try {
            const statusResult = await getDownloadStatus(result.download_id);
            if (statusResult.success) {
              const status = statusResult.status;
              setDownloadStatus(status.status);
              
              if (status.status === 'completed') {
                clearInterval(pollInterval);
                setSuccess('Download completed! Starting file download...');
                setTimeout(() => {
                  downloadFile(result.download_id);
                }, 1000);
              } else if (status.status === 'failed') {
                clearInterval(pollInterval);
                setError(`Download failed: ${status.error || 'Unknown error'}`);
                setDownloadId(null);
              }
            }
          } catch (err) {
            console.error('Error polling status:', err);
          }
        }, 2000);

        // Cleanup interval after 30 minutes
        setTimeout(() => clearInterval(pollInterval), 30 * 60 * 1000);
      } else {
        setError(result.error || 'Failed to initiate download');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleReset = () => {
    setUrl('');
    setVideoInfo(null);
    setDownloadId(null);
    setDownloadStatus(null);
    clearMessages();
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-indigo-600 via-purple-600 to-pink-500 flex items-center justify-center p-4">
      <div className="w-full max-w-lg">
        {/* Header */}
        <div className="text-center mb-8">
          <h1 className="text-4xl font-bold text-white mb-2">YouTube Downloader</h1>
          <p className="text-indigo-100">Download your favorite videos in seconds</p>
          <div className="mt-2 text-sm text-indigo-200">
          
          </div>
        </div>

        {/* Main Card */}
        <div className="bg-white rounded-lg shadow-2xl overflow-hidden">
          {/* Error Message */}
          {error && <ErrorMessage message={error} onClose={() => setError(null)} />}

          {/* Success Message */}
          {success && <SuccessMessage message={success} onClose={() => setSuccess(null)} />}

          {/* URL Input Section */}
          {!videoInfo && (
            <div className="p-8">
              <form onSubmit={handleFetchVideoInfo}>
                <div className="mb-4">
                  <label className="block text-sm font-semibold text-gray-700 mb-2">
                    YouTube URL
                  </label>
                  <input
                    type="text"
                    value={url}
                    onChange={handleUrlChange}
                    placeholder="https://www.youtube.com/watch?v=..."
                    className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition"
                  />
                </div>
                <button
                  type="submit"
                  disabled={loading || !url.trim()}
                  className="w-full bg-indigo-600 text-white font-semibold py-3 rounded-lg hover:bg-indigo-700 transition disabled:bg-gray-400 disabled:cursor-not-allowed flex items-center justify-center"
                >
                  {loading ? (
                    <>
                      <span className="inline-block w-5 h-5 border-2 border-white border-t-transparent rounded-full spin mr-2"></span>
                      Fetching Info...
                    </>
                  ) : (
                    'Fetch Video Info'
                  )}
                </button>
              </form>
            </div>
          )}

          {/* Video Info Section */}
          {videoInfo && !downloadId && (
            <div className="p-8 fade-in">
              <VideoInfo video={videoInfo} />

              {/* Format & Quality Selection */}
              <div className="mt-8 space-y-6">
                <div>
                  <label className="block text-sm font-semibold text-gray-700 mb-3">
                    Format
                  </label>
                  <div className="grid grid-cols-2 gap-3">
                    {formatOptions.map((option) => (
                      <button
                        key={option.value}
                        onClick={() => setSelectedFormat(option.value)}
                        className={`p-3 rounded-lg font-semibold transition ${
                          selectedFormat === option.value
                            ? 'bg-indigo-600 text-white'
                            : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                        }`}
                      >
                        {option.label}
                      </button>
                    ))}
                  </div>
                </div>

                {selectedFormat === 'video' && (
                  <QualitySelector
                    selectedQuality={selectedQuality}
                    onQualityChange={setSelectedQuality}
                    qualityOptions={qualityOptions}
                  />
                )}
              </div>

              {/* Action Buttons */}
              <div className="mt-8 flex gap-3">
                <button
                  onClick={handleDownload}
                  disabled={loading}
                  className="flex-1 bg-green-600 text-white font-semibold py-3 rounded-lg hover:bg-green-700 transition disabled:bg-gray-400 disabled:cursor-not-allowed flex items-center justify-center"
                >
                  {loading ? (
                    <>
                      <span className="inline-block w-5 h-5 border-2 border-white border-t-transparent rounded-full spin mr-2"></span>
                      Downloading...
                    </>
                  ) : (
                    '⬇️ Download'
                  )}
                </button>
                <button
                  onClick={handleReset}
                  className="flex-1 bg-gray-300 text-gray-800 font-semibold py-3 rounded-lg hover:bg-gray-400 transition"
                >
                  Back
                </button>
              </div>
            </div>
          )}

          {/* Download Progress Section */}
          {downloadId && (
            <div className="p-8 fade-in">
              <DownloadProgress
                status={downloadStatus}
                videoTitle={videoInfo?.title || 'Video'}
              />
            </div>
          )}
        </div>

        {/* Footer */}
        <div className="text-center mt-8 text-indigo-100 text-sm">
          <p>Made with ❤️ for YouTube lovers</p>
        </div>
      </div>
    </div>
  );
}

export default App;
