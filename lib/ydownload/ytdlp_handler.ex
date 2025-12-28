defmodule Ydownload.YtdlpHandler do
  @moduledoc """
  Handles interactions with yt-dlp for video extraction and downloading.
  """

  require Logger

  @doc """
  Extract video information without downloading.
  Returns a map with video metadata.
  """
  def get_video_info(url) do
    case validate_youtube_url(url) do
      {:ok, _url} ->
        extract_info(url)

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Validate if the provided URL is a valid YouTube URL.
  """
  def validate_youtube_url(url) do
    cond do
      String.match?(url, ~r/^https?:\/\/(www\.)?youtube\.com\/watch\?v=[\w\-]+/) ->
        {:ok, url}

      String.match?(url, ~r/^https?:\/\/(www\.)?youtu\.be\/[\w\-]+/) ->
        {:ok, url}

      String.match?(url, ~r/^https?:\/\/(www\.)?youtube\.com\/playlist\?list=[\w\-]+/) ->
        {:ok, url}

      true ->
        {:error, "Invalid YouTube URL format"}
    end
  end

  @doc """
  Extract video information from YouTube using yt-dlp.
  """
  defp extract_info(url) do
    command = Ydownload.Config.ytdlp_command()

    args = [
      "-j",
      "--no-warnings",
      "--socket-timeout",
      "30",
      url
    ]

    case System.cmd(command, args, stderr_to_stdout: true) do
      {output, 0} ->
        case Jason.decode(output) do
          {:ok, info} ->
            format_video_info(info)

          {:error, _} ->
            {:error, "Failed to parse video information"}
        end

      {error_msg, _code} ->
        Logger.warning("yt-dlp error: #{error_msg}")
        {:error, "Failed to extract video information"}
    end
  rescue
    e ->
      Logger.error("Exception in extract_info: #{inspect(e)}")
      {:error, "Failed to extract video information"}
  end

  @doc """
  Download video with specified format and quality.
  """
  def download_video(url, format, quality, output_path) do
    case validate_youtube_url(url) do
      {:ok, _url} ->
        perform_download(url, format, quality, output_path)

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp perform_download(url, format, quality, output_path) do
    command = Ydownload.Config.ytdlp_command()

    format_spec = build_format_spec(format, quality)

    args = [
      "-f",
      format_spec,
      "--socket-timeout",
      "30",
      "-o",
      output_path,
      "--quiet",
      "--no-warnings",
      url
    ]

    case System.cmd(command, args, stderr_to_stdout: true) do
      {_output, 0} ->
        {:ok, output_path}

      {error_msg, _code} ->
        Logger.warning("Download error: #{error_msg}")
        {:error, "Download failed"}
    end
  rescue
    e ->
      Logger.error("Exception in perform_download: #{inspect(e)}")
      {:error, "Download failed"}
  end

  @doc """
  Build format specification string for yt-dlp.
  Uses combined formats with audio when available.
  """
  defp build_format_spec(format, quality) do
    case format do
      "audio" ->
        # Use best audio format available
        "bestaudio"

      "video" ->
        # Use combined formats (video+audio) for better compatibility
        # Falls back to video-only if combined format not available
        case quality do
          # 1080p combined/video-only formats
          "1080p" -> "96/137/248/22"
          # 720p combined/video-only formats
          "720p" -> "95/136/247/18"
          # 480p combined/video-only formats
          "480p" -> "94/135/244"
          # 360p combined/video-only formats
          "360p" -> "93/134/243/18"
          # Default to best available
          _ -> "18/22"
        end

      _ ->
        "18/22"
    end
  end

  @doc """
  Format video information for API response.
  """
  defp format_video_info(info) do
    {:ok,
     %{
       "id" => Map.get(info, "id"),
       "title" => Map.get(info, "title"),
       "duration" => Map.get(info, "duration", 0),
       "thumbnail" => get_best_thumbnail(Map.get(info, "thumbnails", [])),
       "uploader" => Map.get(info, "uploader"),
       "view_count" => Map.get(info, "view_count", 0),
       "like_count" => Map.get(info, "like_count", 0),
       "formats" => extract_formats(Map.get(info, "formats", []))
     }}
  end

  defp get_best_thumbnail(thumbnails) do
    thumbnails
    |> Enum.sort_by(& &1["height"], :desc)
    |> Enum.at(0, %{})
    |> Map.get("url", "")
  end

  defp extract_formats(formats) do
    formats
    |> Enum.map(fn format ->
      %{
        "format_id" => Map.get(format, "format_id"),
        "format_note" => Map.get(format, "format_note"),
        "ext" => Map.get(format, "ext"),
        "width" => Map.get(format, "width"),
        "height" => Map.get(format, "height"),
        "filesize" => Map.get(format, "filesize")
      }
    end)
    |> Enum.uniq_by(& &1["height"])
  end
end
