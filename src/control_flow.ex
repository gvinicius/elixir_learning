active_status = :active

fun =
  fn value ->
    case value do
      %{status: ^active_status} -> :active
      %{status: _other_status} -> :inactive

      %{age: nil} -> :age_missing
      %{age: age} when is_integer(age) and age >= 18 -> :adult
      %{age: age} when is_integer(age) -> :minor

      _ -> :default
      end
    end

IO.inspect(fun.(%{status: :active}))
IO.inspect(fun.(%{status: :some_other_status}))
IO.inspect(fun.(%{age: nil}))
IO.inspect(fun.(%{age: 18}))
IO.inspect(fun.(%{age: 17}))

IO.inspect(fun.(nil))
