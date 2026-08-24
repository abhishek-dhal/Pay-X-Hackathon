defmodule ISupayXWeb.PaymentMethodController do
  use ISupayXWeb, :controller

  alias ISupayX.Repo
  alias ISupayX.Schemas.{Merchant, MerchantPaymentMethod, PaymentMethod}

  def index(conn, _params) do
    api_key = get_req_header(conn, "x-api-key") |> List.first()

    with {:ok, merchant} <- authenticate_merchant(api_key),
         methods <- get_payment_methods(merchant.id) do
      json(conn, %{
        payment_methods:
          Enum.map(methods, fn method ->
            %{
              method_id: method.method_id,
              name: method.name,
              min_amount: method.min_amount,
              max_amount: method.max_amount,
              processing_fee_percent: method.processing_fee_percent
            }
          end)
      })
    else
      {:error, reason} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: reason})
    end
  end

  defp authenticate_merchant(nil), do: {:error, "Missing API key"}

  defp authenticate_merchant(api_key) do
    case Repo.get_by(Merchant, api_key: api_key) do
      nil ->
        {:error, "Invalid API key"}

      %Merchant{is_active: false} ->
        {:error, "Merchant is inactive"}

      merchant ->
        {:ok, merchant}
    end
  end

  defp get_payment_methods(merchant_id) do
    MerchantPaymentMethod
    |> Repo.all()
    |> Enum.filter(fn merchant_method ->
      merchant_method.merchant_id == merchant_id &&
        merchant_method.is_enabled
    end)
    |> Enum.map(fn merchant_method ->
      Repo.get!(PaymentMethod, merchant_method.payment_method_id)
    end)
  end
end
