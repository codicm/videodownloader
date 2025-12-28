defmodule YdownloadWeb.FileController do
  use YdownloadWeb, :controller
  require Logger

  @moduledoc """
  Controller for streaming downloaded files.
  """

  def download(conn, %{"id" => download_id}) do
    case Ydownload.DownloadManager.get_file_path(download_id) do
      {:ok, file_path} ->
        case File.exists?(file_path) do
          true ->
            filename = Path.basename(file_path)

            conn
            |> put_resp_header("content-disposition", "attachment; filename=\"#{filename}\"")
            |> put_resp_header("content-type", "application/octet-stream")
            |> send_file(200, file_path)

          false ->
            conn
            |> put_status(404)
            |> json(%{
              success: false,
              error: "File not found"
            })
        end

      {:error, reason} ->
        conn
        |> put_status(404)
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
