defmodule ISupayX.Compliance do
  @max_compliance_amount Decimal.new("200000")

  def check(params) do
    with :ok <- validate_currency(params),
         :ok <- validate_reference_id(params),
         :ok <- validate_customer_email(params),
         :ok <- validate_compliance_amount(params) do
      :ok
    end
  end

  defp validate_currency(params) do
    case params["currency"] do
      "INR" ->
        :ok

      nil ->
        {:error, "Currency is required"}

      _ ->
        {:error, "Unsupported currency"}
    end
  end

  defp validate_reference_id(params) do
    case params["reference_id"] do
      reference_id when is_binary(reference_id) and byte_size(reference_id) > 0 ->
        :ok

      _ ->
        {:error, "Reference ID is required"}
    end
  end

  defp validate_customer_email(params) do
    case params["customer_email"] do
      email when is_binary(email) ->
        if String.contains?(email, "@") do
          :ok
        else
          {:error, "Invalid customer email"}
        end

      _ ->
        {:error, "Customer email is required for compliance"}
    end
  end

  defp validate_compliance_amount(params) do
    case Decimal.cast(params["amount"]) do
      {:ok, amount} ->
        if Decimal.compare(amount, @max_compliance_amount) == :gt do
          {:error, "Amount exceeds compliance threshold"}
        else
          :ok
        end

      :error ->
        {:error, "Invalid amount"}
    end
  end
end
