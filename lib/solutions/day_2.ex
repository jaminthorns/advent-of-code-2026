defmodule Solutions.Day2 do
  @behaviour Solution

  colors = Enum.with_index(~w(r o y g b v))

  distances =
    for {from, from_index} <- colors,
        {to, to_index} <- colors,
        into: %{} do
      {{from, to}, rem(to_index - from_index + 5, 6) + 1}
    end

  @distances distances

  @doc """
  iex> solve_part_1("obbvb")
  16

  iex> solve_part_1("roygbv")
  11

  iex> solve_part_1("vbgyor")
  30

  iex> solve_part_1("vvvvvv")
  35
  """
  def solve_part_1(input) do
    input
    |> waypoints()
    |> total_distance()
  end

  @doc """
  iex> solve_part_2("rybryb")
  32

  iex> solve_part_2("vrvbvg")
  33

  iex> solve_part_2("groovyyoyo")
  55

  iex> solve_part_2("roygbvroygbvroygbv")
  103
  """
  def solve_part_2(input) do
    input
    |> waypoints()
    |> rearrange()
    |> total_distance()
  end

  defp waypoints(input) do
    waypoints =
      input
      |> String.trim()
      |> String.graphemes()

    ["r" | waypoints]
  end

  defp total_distance(waypoints) do
    waypoints
    |> Enum.zip(Enum.drop(waypoints, 1))
    |> Enum.sum_by(&Map.get(@distances, &1))
  end

  defp rearrange([last]), do: [last]

  defp rearrange([current | rest]) do
    next = Enum.max_by(rest, &Map.get(@distances, {current, &1}))
    rest = [next | List.delete(rest, next)]

    [current | rearrange(rest)]
  end
end
