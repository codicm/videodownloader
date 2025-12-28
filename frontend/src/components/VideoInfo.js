import React from 'react';

function VideoInfo({ video }) {
  const formatDuration = (seconds) => {
    if (!seconds) return 'Unknown';
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = seconds % 60;

    if (hours > 0) {
      return `${hours}h ${minutes}m ${secs}s`;
    }
    return `${minutes}m ${secs}s`;
  };

  const formatViewCount = (count) => {
    if (!count) return '0 views';
    if (count >= 1000000) return `${(count / 1000000).toFixed(1)}M views`;
    if (count >= 1000) return `${(count / 1000).toFixed(1)}K views`;
    return `${count} views`;
  };

  return (
    <div className="space-y-4">
      {/* Thumbnail */}
      {video.thumbnail && (
        <div className="rounded-lg overflow-hidden shadow-md">
          <img
            src={video.thumbnail}
            alt={video.title}
            className="w-full h-48 object-cover"
          />
        </div>
      )}

      {/* Video Details */}
      <div>
        <h2 className="text-xl font-bold text-gray-800 mb-2">{video.title}</h2>
        <p className="text-sm text-gray-600">{video.uploader || 'Unknown Channel'}</p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-3 gap-4 pt-4 border-t border-gray-200">
        <div className="text-center">
          <p className="text-gray-600 text-sm">Duration</p>
          <p className="font-semibold text-gray-800">{formatDuration(video.duration)}</p>
        </div>
        <div className="text-center">
          <p className="text-gray-600 text-sm">Views</p>
          <p className="font-semibold text-gray-800 text-sm">{formatViewCount(video.view_count)}</p>
        </div>
        <div className="text-center">
          <p className="text-gray-600 text-sm">Likes</p>
          <p className="font-semibold text-gray-800 text-sm">{formatViewCount(video.like_count)}</p>
        </div>
      </div>
    </div>
  );
}

export default VideoInfo;
