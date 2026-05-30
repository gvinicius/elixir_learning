defmodule LearningElixir.Permissions do
 def check_access(details) do
  with {:ok, age} <- get_age(details),
    :ok <- check_adult(age) do
    :ok
    end
  end

  defp get_age(details) do
    case details do
      %{age: age} when is_integer(age) -> {:ok, age}
      %{age: _age} -> {:error, :not_invalid}
      _ -> {:error, :not_adult}
      end
    end

  defp check_adult(age) do
    if age >= 18, do: :ok, else: {:error, :not_adult}
  end
end


IO.inspect(LearningElixir.Permissions.check_access(%{age: 17}))
IO.inspect(LearningElixir.Permissions.check_access(%{age: 18}))

