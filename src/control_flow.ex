active_status = :active

adult? = fn age -> age >= 18 end

details = %{name: "Peter", age: 32}



fun =
  fn details ->
    with %{age: age} <- details,
      true <- adult?.(age) do
      :ok
      else
      %{} -> {:error, :age_missing}
      false -> {:error, :not_adult}
      end
      end

#IO.inspect(fun.(%{status: :active}))
#IO.inspect(fun.(%{status: :some_other_status}))
#IO.inspect(fun.(%{age: nil}))
#IO.inspect(fun.(%{age: 18}))
IO.inspect(fun.(%{age: 17}))
IO.inspect(fun.(%{age: 18}))
IO.inspect(fun.(%{}))

#IO.inspect(fun.(nil))
