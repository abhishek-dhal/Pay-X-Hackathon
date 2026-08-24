defmodule ISupayX.Schemas.MerchantPaymentMethod do
  use Ecto.Schema
  import Ecto.Changeset

  schema "merchant_payment_methods" do
    field :custom_fee_percent, :decimal
    field :is_enabled, :boolean
    field :priority, :integer

    belongs_to :merchant, ISupayX.Schemas.Merchant
    belongs_to :payment_method, ISupayX.Schemas.PaymentMethod

    timestamps()
  end

  def changeset(merchant_payment_method, attrs) do
    merchant_payment_method
    |> cast(attrs, [
      :merchant_id,
      :payment_method_id,
      :custom_fee_percent,
      :is_enabled,
      :priority
    ])
    |> validate_required([
      :merchant_id,
      :payment_method_id,
      :custom_fee_percent,
      :is_enabled,
      :priority
    ])
    |> foreign_key_constraint(:merchant_id)
    |> foreign_key_constraint(:payment_method_id)
  end
end
