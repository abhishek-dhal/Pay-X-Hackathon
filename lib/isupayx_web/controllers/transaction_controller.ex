defmodule ISupayXWeb.TransactionController do
  use ISupayXWeb, :controller

  alias ISupayX.Compliance
  alias ISupayX.Repo
  alias ISupayX.Schemas.{PaymentMethod, Transaction}

  import Ecto.Query

  def create(conn, params) do
    merchant = conn.assigns.merchant
    idempotency_key = get_req_header(conn, "idempotency-key") |> List.first()

    with :ok <- validate_idempotency_key(idempotency_key),
         {:ok, existing_transaction} <-
           find_existing_transaction(merchant, idempotency_key),
         {:ok, transaction} <-
           process_transaction(
             existing_transaction,
             merchant,
             idempotency_key,
             params
           ) do
      conn
      |> put_status(if existing_transaction, do: :ok, else: :created)
      |> json(%{
        transaction_id: transaction.transaction_id,
        status: transaction.status,
        amount: transaction.amount,
        currency: transaction.currency,
        payment_method: transaction.payment_method.method_id,
        reference_id: transaction.reference_id
      })
    else
      {:error, message} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: message})
    end
  end

  defp validate_idempotency_key(nil), do: {:error, "Idempotency-Key is required"}
  defp validate_idempotency_key(""), do: {:error, "Idempotency-Key is required"}
  defp validate_idempotency_key(_key), do: :ok

  defp find_existing_transaction(merchant, idempotency_key) do
    transaction =
      from(t in Transaction,
        where:
          t.merchant_id == ^merchant.id and
            t.idempotency_key == ^idempotency_key,
        preload: [:payment_method]
      )
      |> Repo.one()

    {:ok, transaction}
  end

  defp process_transaction(
         existing_transaction,
         _merchant,
         _idempotency_key,
         _params
       )
       when not is_nil(existing_transaction) do
    {:ok, existing_transaction}
  end

  defp process_transaction(nil, merchant, idempotency_key, params) do
    with {:ok, amount} <- parse_amount(params["amount"]),
         {:ok, payment_method} <- get_payment_method(params["payment_method_id"]),
         :ok <- validate_amount(amount, merchant, payment_method),
         :ok <- validate_daily_limit(amount, merchant),
         :ok <- Compliance.check(params),
         {:ok, transaction} <-
           create_transaction(
             merchant,
             payment_method,
             idempotency_key,
             params,
             amount
           ) do
      transaction =
        Repo.preload(transaction, :payment_method)

      {:ok, transaction}
    end
  end

  defp parse_amount(nil), do: {:error, "Amount is required"}

  defp parse_amount(amount) when is_binary(amount) do
    case Decimal.cast(amount) do
      {:ok, decimal} ->
        {:ok, decimal}

      :error ->
        {:error, "Invalid amount"}
    end
  end

  defp parse_amount(amount) when is_number(amount) do
    {:ok, Decimal.from_float(amount / 1)}
  end

  defp parse_amount(_), do: {:error, "Invalid amount"}

  defp get_payment_method(method_id) do
    case Repo.get_by(PaymentMethod, method_id: method_id, is_active: true) do
      nil ->
        {:error, "Payment method not found or inactive"}

      payment_method ->
        {:ok, payment_method}
    end
  end

  defp validate_amount(amount, merchant, payment_method) do
    cond do
      Decimal.compare(amount, Decimal.new("0")) != :gt ->
        {:error, "Amount must be greater than zero"}

      Decimal.compare(amount, payment_method.min_amount) == :lt ->
        {:error, "Amount is below the payment method minimum"}

      Decimal.compare(amount, payment_method.max_amount) == :gt ->
        {:error, "Amount exceeds the payment method maximum"}

      Decimal.compare(amount, merchant.per_transaction_limit) == :gt ->
        {:error, "Amount exceeds merchant per-transaction limit"}

      true ->
        :ok
    end
  end

  defp validate_daily_limit(amount, merchant) do
    today_start =
      Date.utc_today()
      |> NaiveDateTime.new!(~T[00:00:00])

    tomorrow_start =
      NaiveDateTime.add(today_start, 86_400, :second)

    daily_total =
      from(t in Transaction,
        where:
          t.merchant_id == ^merchant.id and
            t.inserted_at >= ^today_start and
            t.inserted_at < ^tomorrow_start,
        select: coalesce(sum(t.amount), 0)
      )
      |> Repo.one()
      |> Decimal.new()

    new_total =
      Decimal.add(daily_total, amount)

    if Decimal.compare(new_total, merchant.daily_transaction_limit) == :gt do
      {:error, "Amount exceeds merchant daily transaction limit"}
    else
      :ok
    end
  end

  defp create_transaction(
         merchant,
         payment_method,
         idempotency_key,
         params,
         amount
       ) do
    transaction_id =
      "txn_" <> Ecto.UUID.generate()

    attrs = %{
      transaction_id: transaction_id,
      idempotency_key: idempotency_key,
      merchant_id: merchant.id,
      payment_method_id: payment_method.id,
      amount: amount,
      currency: params["currency"] || "INR",
      reference_id: params["reference_id"],
      customer_email: params["customer_email"],
      customer_phone: params["customer_phone"],
      status: "processing"
    }

    %Transaction{}
    |> Transaction.changeset(attrs)
    |> Repo.insert()
  end
end
