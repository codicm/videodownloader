defmodule Ydownload.DownloadManager do
  @moduledoc """
  Manages video downloads and file operations using GenServer for state management.
  """

  use GenServer
  require Logger

  # Client API

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @doc """
  Initiate a video download.
  """
  def download_video(url, format, quality) do
    GenServer.call(__MODULE__, {:download_video, url, format, quality})
  end

  @doc """
  Get download status by ID.
  """
  def get_download_status(id) do
    GenServer.call(__MODULE__, {:get_status, id})
  end

  @doc """
  Get file path for download ID.
  """
  def get_file_path(id) do
    GenServer.call(__MODULE__, {:get_file_path, id})
  end

  # Server Callbacks

  @impl true
  def init(_opts) do
    Ydownload.Config.ensure_download_dir!()

    # Start cleanup process (check every 5 minutes)
    schedule_cleanup()

    {:ok, %{downloads: %{}, active_downloads: 0}}
  end

  @impl true
  def handle_call({:download_video, url, format, quality}, _from, state) do
    id = UUID.uuid4()

    case check_rate_limit(url) do
      {:error, reason} ->
        {:reply, {:error, reason}, state}

      :ok ->
        Task.start_link(fn ->
          perform_download_task(id, url, format, quality)
        end)

        new_state =
          put_in(state, [:downloads, id], %{
            status: "processing",
            url: url,
            format: format,
            quality: quality,
            started_at: System.system_time(:second)
          })

        {:reply, {:ok, id}, new_state}
    end
  end

  @impl true
  def handle_call({:get_status, id}, _from, state) do
    result = Map.get(state.downloads, id)
    {:reply, result, state}
  end

  @impl true
  def handle_call({:get_file_path, id}, _from, state) do
    case Map.get(state.downloads, id) do
      %{file_path: path} -> {:reply, {:ok, path}, state}
      _ -> {:reply, {:error, "Download not found"}, state}
    end
  end

  @impl true
  def handle_info(:cleanup, state) do
    new_state = cleanup_old_files(state)
    schedule_cleanup()
    {:noreply, new_state}
  end

  defp perform_download_task(id, url, format, quality) do
    file_path = generate_output_path(format)

    case Ydownload.YtdlpHandler.download_video(url, format, quality, file_path) do
      {:ok, _path} ->
        file_size = File.stat!(file_path).size

        GenServer.call(
          __MODULE__,
          {:update_download, id,
           %{
             status: "completed",
             file_path: file_path,
             file_size: file_size,
             completed_at: System.system_time(:second)
           }}
        )

      {:error, reason} ->
        Logger.error("Download failed for #{id}: #{reason}")

        GenServer.call(
          __MODULE__,
          {:update_download, id,
           %{
             status: "failed",
             error: reason
           }}
        )
    end
  end

  defp generate_output_path(format) do
    filename = "#{UUID.uuid4()}.#{get_file_extension(format)}"
    Path.join(Ydownload.Config.download_dir(), filename)
  end

  defp get_file_extension(format) do
    case format do
      "audio" -> "m4a"
      "video" -> "mp4"
      _ -> "mp4"
    end
  end

  defp check_rate_limit(ip_or_url) do
    # In production, you would check against IP rate limiting
    # For now, we'll do a simple check
    :ok
  end

  defp cleanup_old_files(state) do
    retention_seconds = Ydownload.Config.file_retention_seconds()
    current_time = System.system_time(:second)

    new_downloads =
      state.downloads
      |> Enum.filter(fn {_id, info} ->
        case info do
          %{completed_at: completed_at, file_path: path} ->
            if current_time - completed_at > retention_seconds do
              File.rm(path)
              false
            else
              true
            end

          _ ->
            true
        end
      end)
      |> Map.new()

    %{state | downloads: new_downloads}
  end

  defp schedule_cleanup do
    Process.send_after(self(), :cleanup, 5 * 60 * 1000)
  end

  def handle_call({:update_download, id, updates}, _from, state) do
    new_downloads =
      Map.update(state.downloads, id, %{}, fn info ->
        Map.merge(info, updates)
      end)

    {:reply, :ok, %{state | downloads: new_downloads}}
  end
end
