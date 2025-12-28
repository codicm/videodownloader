defmodule Ydownload.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      YdownloadWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:ydownload, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Ydownload.PubSub},
      # Start download manager for handling video downloads
      Ydownload.DownloadManager,
      # Start to serve requests, typically the last entry
      YdownloadWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Ydownload.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    YdownloadWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
