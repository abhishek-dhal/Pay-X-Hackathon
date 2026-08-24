defmodule ISupayXWeb.Plugs.MerchantAuth do
  import Plug.Conn
  import Ecto.Query

  alias ISupayX.Repo
  alias ISupayX.Schemas.Merchant

  def init(opts), do: opts

  def call(conn, _opts) do
    case get_req_header(conn, "x-api-key") do
      [api_key] ->
        authenticate(conn, api_key)

      _ ->
        unauthorized(conn, "Missing API key")
    end
  end

  defp authenticate(conn, api_key) do
    merchant =
      Merchant
      |> where([m], m.api_key == ^api_key)
      |> Repo.one()

    cond do
      is_nil(merchant) ->
        unauthorized(conn, "Invalid API key")

      not merchant.is_active ->
        unauthorized(conn, "Merchant is inactive")

      merchant.kyc_status not in ["approved", "verified"] ->
        unauthorized(conn, "Merchant KYC is not approved")

      true ->
        assign(conn, :merchant, merchant)
    end
  end

  defp unauthorized(conn, message) do
    conn
    |> put_status(:unauthorized)
    |> put_resp_content_type("application/json")
    |> send_resp(
      401,
      Jason.encode!(%{
        error: message
      })
    )
    |> halt()
  end
end
