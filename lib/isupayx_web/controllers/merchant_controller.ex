defmodule ISupayXWeb.MerchantController do
  use ISupayXWeb, :controller

  def me(conn, _params) do
    merchant = conn.assigns.merchant

    json(conn, %{
      merchant_id: merchant.merchant_id,
      name: merchant.name,
      email: merchant.email,
      kyc_status: merchant.kyc_status
    })
  end
end
