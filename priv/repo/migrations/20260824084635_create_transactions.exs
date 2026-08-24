defmodule ISupayX.Repo.Migrations.CreateTransactions do
  use Ecto.Migration

  def change do
    create table(:transactions) do
      add :transaction_id, :string, null: false
      add :merchant_id, references(:merchants, on_delete: :restrict), null: false
      add :payment_method_id, references(:payment_methods, on_delete: :restrict), null: false

      add :amount, :decimal, null: false
      add :currency, :string, null: false
      add :status, :string, null: false
      add :reference_id, :string, null: false

      add :customer_email, :string
      add :customer_phone, :string

      timestamps()
    end

    create unique_index(:transactions, [:transaction_id])
    create index(:transactions, [:merchant_id])
    create index(:transactions, [:payment_method_id])
    create index(:transactions, [:reference_id])
    create index(:transactions, [:merchant_id, :inserted_at])
  end
end
