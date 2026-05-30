active_status = :active

adult? = fn age -> age >= 18 end

fun =
  fn value ->
    cond do
      value == active_status -> :active
      is_integer(value) && adult?.(value) -> :adult
      is_integer(value) -> :minor


      true -> :default
      end
    end

#IO.inspect(fun.(%{status: :active}))
#IO.inspect(fun.(%{status: :some_other_status}))
#IO.inspect(fun.(%{age: nil}))
#IO.inspect(fun.(%{age: 18}))
#IO.inspect(fun.(%{age: 17}))
IO.inspect(fun.(17))

#IO.inspect(fun.(nil))
