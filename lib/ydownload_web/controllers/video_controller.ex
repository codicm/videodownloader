defmodule YdownloadWeb.VideoController do
  use YdownloadWeb, :controller
  require Logger

  @moduledoc """
  Controller for handling video-related API endpoints.
  """

  def info(conn, %{"url" => url}) do
    case Ydownload.YtdlpHandler.get_video_info(url) do
      {:ok, info} ->
        json(conn, %{
          success: true,
          data: info
        })

      {:error, reason} ->
        conn
        |> put_status(400)
        |> json(%{
          success: false,
          error: reason
        })
    end
  end

  def info(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{
      success: false,
      error: "URL parameter is required"
    })
  end

  def download(conn, %{"url" => url, "format" => format, "quality" => quality}) do
    case Ydownload.DownloadManager.download_video(url, format, quality) do
      {:ok, download_id} ->
        json(conn, %{
          success: true,
          download_id: download_id,
          message: "Download initiated"
        })

      {:error, reason} ->
        conn
        |> put_status(400)
        |> json(%{
          success: false,
          error: reason
        })
    end
  end

  def download(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{
      success: false,
      error: "url, format, and quality parameters are required"
    })
  end

  def status(conn, %{"id" => download_id}) do
    case Ydownload.DownloadManager.get_download_status(download_id) do
      nil ->
        conn
        |> put_status(404)
        |> json(%{
          success: false,
          error: "Download not found"
        })

      status ->
        json(conn, %{
          success: true,
          status: status
        })
    end
  end

  def status(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{
      success: false,
      error: "Download ID parameter is required"
    })
  end

  def options(conn, _params) do
    conn
    |> put_resp_header("access-control-allow-methods", "GET, POST, PUT, DELETE, OPTIONS")
    |> put_resp_header("access-control-allow-headers", "Content-Type, Authorization")
    |> send_resp(204, "")
  end
end
