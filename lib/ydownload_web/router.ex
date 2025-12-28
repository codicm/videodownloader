defmodule YdownloadWeb.Router do
  use YdownloadWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {YdownloadWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug CORSPlug, origins: [Ydownload.Config.frontend_url()]
  end

  scope "/", YdownloadWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Other scopes may use custom stacks.
  scope "/api", YdownloadWeb do
    pipe_through :api

    options "/video/info", VideoController, :options
    post "/video/info", VideoController, :info

    options "/video/download", VideoController, :options
    post "/video/download", VideoController, :download

    options "/video/status/:id", VideoController, :options
    get "/video/status/:id", VideoController, :status

    options "/download/:id", FileController, :options
    get "/download/:id", FileController, :download
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:ydownload, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: YdownloadWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
