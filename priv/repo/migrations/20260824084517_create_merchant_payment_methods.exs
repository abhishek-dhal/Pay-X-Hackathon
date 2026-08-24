defmodule ISupayX.Repo.Migrations.CreateMerchantPaymentMethods do
  use Ecto.Migration

  def change do
    create table(:merchant_payment_methods) do
      add :merchant_id, references(:merchants, on_delete: :delete_all), null: false

      add :payment_method_id,
          references(:payment_methods, on_delete: :delete_all),
          null: false

      add :custom_fee_percent, :decimal, null: false
      add :is_enabled, :boolean, default: true, null: false
      add :priority, :integer, default: 1, null: false

      timestamps()
    end

    create unique_index(
             :merchant_payment_methods,
             [:merchant_id, :payment_method_id]
           )

    create index(:merchant_payment_methods, [:merchant_id])
    create index(:merchant_payment_methods, [:payment_method_id])
  end
end
