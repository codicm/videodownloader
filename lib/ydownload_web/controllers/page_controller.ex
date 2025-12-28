defmodule YdownloadWeb.PageController do
  use YdownloadWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
