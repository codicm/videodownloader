import axios from 'axios';

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:4000/api';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

/**
 * Fetch video information from YouTube URL
 */
export const getVideoInfo = async (url) => {
  try {
    console.log('Fetching video info for:', url);
    const response = await api.post('/video/info', { url });
    console.log('Video info response:', response.data);
    return response.data;
  } catch (error) {
    console.error('Video info error:', error.response?.data || error.message);
    console.error('Full error:', error);
    throw new Error(error.response?.data?.error || error.message || 'Failed to fetch video information');
  }
};

/**
 * Initiate a video download
 */
export const downloadVideo = async (url, format, quality) => {
  try {
    const response = await api.post('/video/download', {
      url,
      format,
      quality,
    });
    return response.data;
  } catch (error) {
    throw new Error(error.response?.data?.error || 'Failed to initiate download');
  }
};

/**
 * Get the status of a download
 */
export const getDownloadStatus = async (downloadId) => {
  try {
    const response = await api.get(`/video/status/${downloadId}`);
    return response.data;
  } catch (error) {
    throw new Error(error.response?.data?.error || 'Failed to fetch download status');
  }
};

/**
 * Stream/download the file
 */
export const downloadFile = (downloadId) => {
  window.location.href = `${API_BASE_URL}/download/${downloadId}`;
};

export default api;
