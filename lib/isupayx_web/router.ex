defmodule ISupayXWeb.Router do
  use ISupayXWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
    plug ISupayXWeb.Plugs.MerchantAuth
  end

  scope "/api", ISupayXWeb do
    pipe_through :api

    get "/merchant", MerchantController, :me
    get "/payment-methods", PaymentMethodController, :index
    post "/transactions", TransactionController, :create
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:isupayx, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should be using anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: ISupayXWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
