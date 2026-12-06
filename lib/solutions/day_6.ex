defmodule Solutions.Day6 do
  @behaviour Solution

  @test_input """
  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
  """

  @doc """
  iex> solve_part_1(#{inspect(@test_input)})
  6
  """
  def solve_part_1(input) do
    grid = grid(input)
    lights = Graph.vertices(grid)
    size = round(length(lights) ** 0.5)

    [side_a, _, side_b, _] = outer_loop(grid)

    middle_index = div(size - 1, 2)
    middle_a = Enum.at(side_a, middle_index)
    middle_b = Enum.at(side_b, middle_index)

    grid
    |> Graph.get_shortest_path(middle_a, middle_b)
    |> Enum.at(middle_index)
  end

  @doc """
  iex> solve_part_2(#{inspect(@test_input)}, 7, [{1, {11, 20}}, {2, {10, 22}}, {3, {12, 20}}])
  "12,22"
  """
  def solve_part_2(
        input,
        target \\ 2026,
        anchors \\ [{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}]
      ) do
    grid = grid(input)

    [side_a1, side_b1, side_a2, side_b2] = outer_loop(grid)

    a_lines = axis_lines(side_a1, Enum.reverse(side_a2), grid)
    b_lines = axis_lines(side_b1, Enum.reverse(side_b2), grid)

    {a_axis, a_offset, a_lines} = axis_transform(a_lines, anchors)
    {b_axis, b_offset, b_lines} = axis_transform(b_lines, anchors)

    a_location = Enum.find_index(a_lines, &(target in &1))
    b_location = Enum.find_index(b_lines, &(target in &1))

    {x, y} =
      case {a_axis, b_axis} do
        {:x, :y} -> {a_location + a_offset, b_location + b_offset}
        {:y, :x} -> {b_location + b_offset, a_location + a_offset}
      end

    "#{x},#{y}"
  end

  def grid(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [node, connected] = String.split(line, "-")
      node = String.to_integer(node)

      connected
      |> String.split(",")
      |> Enum.map(&{node, String.to_integer(&1)})
    end)
    |> Enum.reduce(Graph.new(type: :undirected), &Graph.add_edges(&2, &1))
  end

  defp outer_loop(grid) do
    lights = Graph.vertices(grid)
    size = round(length(lights) ** 0.5)
    corners = Enum.filter(lights, &(length(Graph.edges(grid, &1)) == 2))

    for a <- corners, b <- corners, a != b do
      Graph.get_shortest_path(grid, a, b)
    end
    |> Enum.filter(&(length(&1) == size))
    |> connect_outer_loop()
  end

  defp connect_outer_loop([[start | _] = current | rest]) do
    connector = List.last(current)
    next_index = Enum.find_index(rest, &(List.first(&1) == connector and List.last(&1) != start))

    if is_nil(next_index) do
      [current]
    else
      {next, rest} = List.pop_at(rest, next_index)
      [current | connect_outer_loop([next | rest])]
    end
  end

  defp axis_lines(side_1, side_2, grid) do
    side_1
    |> Enum.zip(side_2)
    |> Enum.map(fn {a, b} -> Graph.get_shortest_path(grid, a, b) end)
  end

  defp axis_transform(lines, anchors) do
    lines_reversed = Enum.reverse(lines)
    x_anchors = Enum.map(anchors, fn {light, {location, _}} -> {light, location} end)
    y_anchors = Enum.map(anchors, fn {light, {_, location}} -> {light, location} end)

    case {
      offsets(lines, x_anchors),
      offsets(lines, y_anchors),
      offsets(lines_reversed, x_anchors),
      offsets(lines_reversed, y_anchors)
    } do
      {[offset], _, _, _} -> {:x, offset, lines}
      {_, [offset], _, _} -> {:y, offset, lines}
      {_, _, [offset], _} -> {:x, offset, lines_reversed}
      {_, _, _, [offset]} -> {:y, offset, lines_reversed}
    end
  end

  defp offsets(lines, axis_anchors) do
    axis_anchors
    |> Enum.map(fn {light, location} -> location - Enum.find_index(lines, &(light in &1)) end)
    |> Enum.uniq()
  end
end
