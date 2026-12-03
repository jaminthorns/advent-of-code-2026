defmodule Util.Grid do
  def new(input, transform \\ &Function.identity/1) do
    [first | _] = lines = String.split(input)
    grid = %{dimensions: {String.length(first), length(lines)}}

    for {line, y} <- Enum.with_index(lines),
        {char, x} <- line |> String.graphemes() |> Enum.with_index(),
        into: grid do
      {{x, y}, transform.(char)}
    end
  end

  def dimensions(%{dimensions: dimensions}), do: dimensions

  def forward(position, translation), do: Stream.iterate(position, &step(&1, translation))

  def step({x, y}, {dx, dy}), do: {x + dx, y + dy}

  def cardinal_directions, do: [up(), down(), left(), right()]
  def diagonal_directions, do: [nw(), ne(), sw(), se()]
  def all_directions, do: cardinal_directions() ++ diagonal_directions()

  def up, do: {0, -1}
  def down, do: {0, 1}
  def left, do: {-1, 0}
  def right, do: {1, 0}

  def nw, do: {-1, -1}
  def ne, do: {1, -1}
  def sw, do: {-1, 1}
  def se, do: {1, 1}

  def rotate_right({0, -1}), do: {1, 0}
  def rotate_right({1, 0}), do: {0, 1}
  def rotate_right({0, 1}), do: {-1, 0}
  def rotate_right({-1, 0}), do: {0, -1}

  def rotate_left({0, -1}), do: {-1, 0}
  def rotate_left({-1, 0}), do: {0, 1}
  def rotate_left({0, 1}), do: {1, 0}
  def rotate_left({1, 0}), do: {0, -1}
end
