defmodule Solutions.Day7 do
  @behaviour Solution

  @test_input """
  A is at 10606,13707
  B is +17,-161 from A
  C is -91,+60 from D
  E is at 10379,13888
  G is +0,-0 from H
  SHOVEL is between F and C
  F is at 9960,13817
  D is between E and B
  """

  @doc """
  iex> solve_part_1(#{inspect(@test_input)})
  "10185,13797"
  """
  def solve_part_1(input) do
    {x, y} =
      input
      |> instructions()
      |> find("SHOVEL")

    "#{x},#{y}"
  end

  def solve_part_2(input) do
    {x, y} =
      input
      |> instructions()
      |> find("X")

    "#{x},#{y}"
  end

  defp instructions(input) do
    patterns = [
      {:at, ~r/([A-Z]+) is at (\d+),(\d+)/},
      {:offset, ~r/([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/},
      {:between, ~r/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/}
    ]

    input
    |> String.split("\n", trim: true)
    |> Enum.flat_map(fn line ->
      Enum.find_value(patterns, fn {instruction, pattern} ->
        case {instruction, Regex.run(pattern, line, capture: :all_but_first)} do
          {_, nil} ->
            nil

          {:at, [loc, x, y]} ->
            [{loc, {:at, String.to_integer(x), String.to_integer(y)}}]

          {:offset, [loc, dx, dy, ref]} ->
            dx = String.to_integer(dx)
            dy = String.to_integer(dy)

            [
              {loc, {{:offset, :original}, ref, dx, dy}},
              {ref, {{:offset, :reverse}, loc, -dx, -dy}}
            ]

          {:between, [loc, a, b]} ->
            [{loc, {:between, a, b}}, {a, {:opposite, b, loc}}, {b, {:opposite, a, loc}}]
        end
      end)
    end)
    |> Enum.reduce(Map.new(), fn {loc, instruction}, instructions ->
      Map.update(instructions, loc, [instruction], &sort_instructions([instruction | &1]))
    end)
    |> Map.new(fn {loc, instructions} -> {loc, List.first(instructions)} end)
  end

  defp sort_instructions(instructions) do
    Enum.sort_by(instructions, fn instruction ->
      case elem(instruction, 0) do
        :at -> 0
        {:offset, :original} -> 1
        :between -> 2
        {:offset, :reverse} -> 3
        :opposite -> 4
      end
    end)
  end

  defp find(instructions, location) do
    case Map.get(instructions, location) do
      {:at, x, y} ->
        {x, y}

      {{:offset, _}, ref, dx, dy} ->
        {ref_x, ref_y} = find(instructions, ref)
        {ref_x + dx, ref_y + dy}

      {:between, a, b} ->
        {ax, ay} = find(instructions, a)
        {bx, by} = find(instructions, b)

        {div(ax + bx, 2), div(ay + by, 2)}

      {:opposite, other, mid} ->
        {other_x, other_y} = find(instructions, other)
        {mid_x, mid_y} = find(instructions, mid)

        {mid_x - (other_x - mid_x), mid_y - (other_y - mid_y)}
    end
  end
end
