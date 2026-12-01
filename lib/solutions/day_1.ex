defmodule Solutions.Day1 do
  @behaviour Solution

  @test_input """
  57
  57
  55
  57
  76
  78
  57
  45
  43
  78
  43
  76
  43
  78
  57
  45
  57
  76
  43
  43
  76
  """

  @doc """
  iex> solve_part_1(#{inspect(@test_input)})
  186276
  """
  def solve_part_1(input) do
    input
    |> ids()
    |> three(:desc)
  end

  @doc """
  iex> solve_part_2(#{inspect(@test_input)})
  193050
  """
  def solve_part_2(input) do
    input
    |> ids()
    |> three(:asc)
  end

  defp ids(input) do
    input
    |> String.split("\n", trim: true)
    |> Util.Parsing.integers()
  end

  defp three(ids, sorter) do
    ids
    |> Enum.frequencies()
    |> Enum.sort_by(&elem(&1, 1), sorter)
    |> Enum.map(&elem(&1, 0))
    |> Enum.take(3)
    |> Enum.product()
  end
end
