import React from 'react';

function DownloadProgress({ status, videoTitle }) {
  const getStatusText = () => {
    switch (status) {
      case 'processing':
        return 'Processing download...';
      case 'downloading':
        return 'Downloading video...';
      case 'completed':
        return 'Download completed!';
      case 'failed':
        return 'Download failed';
      default:
        return 'Preparing...';
    }
  };

  const getProgressPercentage = () => {
    switch (status) {
      case 'processing':
        return 33;
      case 'downloading':
        return 66;
      case 'completed':
        return 100;
      default:
        return 0;
    }
  };

  const isComplete = status === 'completed';
  const isFailed = status === 'failed';

  return (
    <div className="space-y-6">
      {/* Video Title */}
      <div>
        <h3 className="font-semibold text-gray-800 truncate">{videoTitle}</h3>
      </div>

      {/* Progress Bar */}
      <div className="space-y-2">
        <div className="flex items-center justify-between">
          <span className="text-sm font-semibold text-gray-700">Progress</span>
          <span className="text-sm font-semibold text-gray-700">{getProgressPercentage()}%</span>
        </div>
        <div className="w-full bg-gray-200 rounded-full h-3 overflow-hidden">
          <div
            className={`h-full rounded-full transition-all duration-500 ${
              isFailed ? 'bg-red-600' : isComplete ? 'bg-green-600' : 'bg-indigo-600'
            }`}
            style={{ width: `${getProgressPercentage()}%` }}
          ></div>
        </div>
      </div>

      {/* Status Text */}
      <div className="text-center">
        <div className="flex items-center justify-center">
          {!isComplete && !isFailed && (
            <span className="inline-block w-6 h-6 border-3 border-indigo-600 border-t-transparent rounded-full spin mr-3"></span>
          )}
          {isComplete && <span className="text-2xl mr-3">✓</span>}
          {isFailed && <span className="text-2xl mr-3">✕</span>}
          <p className={`text-lg font-semibold ${
            isFailed ? 'text-red-600' : isComplete ? 'text-green-600' : 'text-indigo-600'
          }`}>
            {getStatusText()}
          </p>
        </div>
      </div>

      {/* Status Description */}
      {isComplete && (
        <div className="bg-green-50 border border-green-200 rounded-lg p-4">
          <p className="text-sm text-green-800">
            🎉 Your video is ready! The download should start automatically. If not, please refresh the page.
          </p>
        </div>
      )}

      {isFailed && (
        <div className="bg-red-50 border border-red-200 rounded-lg p-4">
          <p className="text-sm text-red-800">
            ❌ Something went wrong during the download. Please try again with a different video or quality setting.
          </p>
        </div>
      )}
    </div>
  );
}

export default DownloadProgress;
