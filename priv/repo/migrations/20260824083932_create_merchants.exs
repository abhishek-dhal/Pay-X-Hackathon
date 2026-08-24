defmodule ISupayX.Repo.Migrations.CreateMerchants do
  use Ecto.Migration

  def change do
    create table(:merchants) do
      add :merchant_id, :string, null: false
      add :api_key, :string, null: false
      add :name, :string, null: false
      add :email, :string, null: false
      add :onboarding_status, :string, null: false
      add :kyc_status, :string, null: false
      add :daily_transaction_limit, :decimal, null: false
      add :per_transaction_limit, :decimal, null: false
      add :is_active, :boolean, default: true, null: false

      timestamps()
    end

    create unique_index(:merchants, [:merchant_id])
    create unique_index(:merchants, [:api_key])
  end
end
