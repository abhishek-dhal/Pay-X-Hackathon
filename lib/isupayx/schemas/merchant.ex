defmodule ISupayX.Schemas.Merchant do
  use Ecto.Schema
  import Ecto.Changeset

  schema "merchants" do
    field :merchant_id, :string
    field :api_key, :string
    field :name, :string
    field :email, :string
    field :onboarding_status, :string
    field :kyc_status, :string
    field :daily_transaction_limit, :decimal
    field :per_transaction_limit, :decimal
    field :is_active, :boolean

    has_many :transactions, ISupayX.Schemas.Transaction
    has_many :merchant_payment_methods, ISupayX.Schemas.MerchantPaymentMethod

    timestamps()
  end

  def changeset(merchant, attrs) do
    merchant
    |> cast(attrs, [
      :merchant_id,
      :api_key,
      :name,
      :email,
      :onboarding_status,
      :kyc_status,
      :daily_transaction_limit,
      :per_transaction_limit,
      :is_active
    ])
    |> validate_required([
      :merchant_id,
      :api_key,
      :name,
      :email,
      :onboarding_status,
      :kyc_status,
      :daily_transaction_limit,
      :per_transaction_limit,
      :is_active
    ])
    |> unique_constraint(:merchant_id)
    |> unique_constraint(:api_key)
  end
end
