defmodule ISupayX.Schemas.Transaction do
  use Ecto.Schema
  import Ecto.Changeset

  schema "transactions" do
    field :transaction_id, :string
    field :idempotency_key, :string
    field :amount, :decimal
    field :currency, :string
    field :status, :string
    field :reference_id, :string
    field :customer_email, :string
    field :customer_phone, :string

    belongs_to :merchant, ISupayX.Schemas.Merchant
    belongs_to :payment_method, ISupayX.Schemas.PaymentMethod

    timestamps()
  end

  def changeset(transaction, attrs) do
    transaction
    |> cast(attrs, [
      :transaction_id,
      :idempotency_key,
      :merchant_id,
      :payment_method_id,
      :amount,
      :currency,
      :status,
      :reference_id,
      :customer_email,
      :customer_phone
    ])
    |> validate_required([
      :transaction_id,
      :idempotency_key,
      :merchant_id,
      :payment_method_id,
      :amount,
      :currency,
      :status,
      :reference_id
    ])
    |> unique_constraint(:transaction_id)
    |> unique_constraint(:idempotency_key)
    |> foreign_key_constraint(:merchant_id)
    |> foreign_key_constraint(:payment_method_id)
  end
end
