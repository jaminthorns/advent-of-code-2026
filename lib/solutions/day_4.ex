defmodule Solutions.Day4 do
  @behaviour Solution

  @test_input_part_1 """
  rgbrgbrgbr
  ?rv
  o??v???y
  ??bg?v??
  ??b?????
  ???
  """

  @doc """
  iex> solve_part_1(#{inspect(@test_input_part_1)})
  16
  """
  def solve_part_1(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.graphemes/1)
    |> Enum.sum_by(&shortest_length/1)
  end

  @test_input_part_2 """
  rro??
  ?g
  ?g???
  ??r?????
  ??g?
  ??
  yy?v?o
  ???v
  b?g??
  ?y??v?or
  ????r?o
  ??
  ?????
  ?r??v?r
  """

  @doc """
  iex> solve_part_2(#{inspect(@test_input_part_2)})
  16
  """
  def solve_part_2(input) do
    input
    |> String.replace("\n", "")
    |> String.graphemes()
    |> shortest_length()
  end

  defp shortest_length(barcode, length \\ 1) do
    compressed =
      barcode
      |> Enum.with_index()
      |> Enum.reject(&(elem(&1, 0) == "?"))
      |> Enum.map(fn {color, index} -> {color, rem(index, length)} end)
      |> Enum.uniq()

    if compressed == Enum.uniq_by(compressed, &elem(&1, 1)),
      do: length,
      else: shortest_length(barcode, length + 1)
  end
end
