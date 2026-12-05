defmodule Solutions.Day5 do
  @behaviour Solution

  @test_input """
  [9] [*9] [/2] [1->9] [oct] [bksp]
  """

  @doc """
  iex> solve_part_1(#{inspect(@test_input)})
  4268
  """
  def solve_part_1(input) do
    input
    |> buttons()
    |> press_buttons(3, &press/2)
    |> Enum.sum()
  end

  @doc """
  iex> solve_part_2(#{inspect(@test_input)})
  35332647
  """
  def solve_part_2(input) do
    input
    |> buttons()
    |> press_buttons(:infinity, &press_guarded(&1, &2, 4))
    |> Enum.sum()
  end

  defp buttons(input) do
    input
    |> String.split(~r/\s/, trim: true)
    |> Enum.map(fn
      "[" <> <<num::binary-size(1)>> <> "]" ->
        {:append, String.to_integer(num)}

      "[*" <> <<num::binary-size(1)>> <> "]" ->
        {:multiply, String.to_integer(num)}

      "[/" <> <<num::binary-size(1)>> <> "]" ->
        {:divide, String.to_integer(num)}

      "[" <> <<from::binary-size(1)>> <> "->" <> <<to::binary-size(1)>> <> "]" ->
        {:replace, String.to_integer(from), String.to_integer(to)}

      "[oct]" ->
        :octal

      "[bksp]" ->
        :remove
    end)
  end

  defp press_buttons(buttons, max, press_fun, values \\ MapSet.new([0]), count \\ 0) do
    new_values =
      for value <- values, button <- buttons, into: values do
        press_fun.(button, value)
      end

    if count == max or MapSet.equal?(values, new_values),
      do: values,
      else: press_buttons(buttons, max, press_fun, new_values, count + 1)
  end

  defp press_guarded(button, val, max_digits) do
    new_val = press(button, val)

    if new_val >= Integer.pow(10, max_digits),
      do: val,
      else: new_val
  end

  defp press({:append, num}, val), do: Integer.undigits(Integer.digits(val) ++ [num])
  defp press({:multiply, num}, val), do: val * num
  defp press({:divide, num}, val), do: div(val, num)

  defp press({:replace, from, to}, val) do
    val
    |> Integer.digits()
    |> Enum.map(&with(^from <- &1, do: to))
    |> Integer.undigits()
  end

  defp press(:octal, val), do: val |> Integer.digits(8) |> Integer.undigits()
  defp press(:remove, val), do: val |> Integer.digits() |> Enum.drop(-1) |> Integer.undigits()
end
