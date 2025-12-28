defmodule Ydownload.Config do
  @moduledoc """
  Configuration module for YouTube downloader application.
  Handles all application-level settings and environment variables.
  """

  @doc """
  Get the download directory path from environment or use default.
  """
  def download_dir do
    System.get_env("DOWNLOAD_DIR", "./downloads")
  end

  @doc """
  Get maximum concurrent downloads allowed.
  """
  def max_concurrent_downloads do
    System.get_env("MAX_CONCURRENT_DOWNLOADS", "5")
    |> String.to_integer()
  end

  @doc """
  Get file retention time in seconds (default 1 hour = 3600 seconds).
  """
  def file_retention_seconds do
    System.get_env("FILE_RETENTION_SECONDS", "3600")
    |> String.to_integer()
  end

  @doc """
  Get rate limit (requests per minute per IP).
  """
  def rate_limit_requests do
    System.get_env("RATE_LIMIT_REQUESTS", "5")
    |> String.to_integer()
  end

  @doc """
  Get rate limit window in seconds (default 60 seconds = 1 minute).
  """
  def rate_limit_window_seconds do
    System.get_env("RATE_LIMIT_WINDOW_SECONDS", "60")
    |> String.to_integer()
  end

  @doc """
  Get maximum file size in bytes (default 2GB).
  """
  def max_file_size_bytes do
    System.get_env("MAX_FILE_SIZE_BYTES", "2147483648")
    |> String.to_integer()
  end

  @doc """
  Get frontend URL for CORS configuration.
  """
  def frontend_url do
    System.get_env("FRONTEND_URL", "http://localhost:3000")
  end

  @doc """
  Get YT-DLP command path.
  """
  def ytdlp_command do
    System.get_env("YTDLP_COMMAND", "yt-dlp")
  end

  @doc """
  Get FFmpeg command path.
  """
  def ffmpeg_command do
    System.get_env("FFMPEG_COMMAND", "ffmpeg")
  end

  @doc """
  Ensure download directory exists.
  """
  def ensure_download_dir! do
    dir = download_dir()
    File.mkdir_p!(dir)
    dir
  end
end
