defmodule Solutions.Day3 do
  alias Util.Grid

  @behaviour Solution

  @test_inputs_part_1 [
    {1,
     """
     #...#
     .....
     .....
     .....
     #...#
     """},
    {1,
     """
     .#..#
     .....
     .....
     .#..#
     .....
     """},
    {1,
     """
     .....
     .....
     .##..
     .##..
     .....
     """},
    {1,
     """
     #.###
     .##.#
     ##.##
     .#.#.
     .##.#
     """},
    {2,
     """
     #..#
     .##.
     .##.
     #..#
     """},
    {2,
     """
     #...#
     .....
     ..#.#
     .....
     #.#.#
     """},
    {2,
     """
     #...#..
     .......
     ..#...#
     .......
     #...#..
     .......
     ..#...#
     """},
    {2,
     """
     .##..
     .##.#
     .....
     #.##.
     ..##.
     """},
    {5,
     """
     #.#.#
     .....
     #.#.#
     .....
     #.#.#
     """},
    {30,
     """
     #####
     #####
     #####
     #####
     #####
     """}
  ]

  @doc """
  iex> Enum.map(#{@test_inputs_part_1 |> Enum.map(&elem(&1, 1)) |> inspect()}, &solve_part_1/1)
  #{@test_inputs_part_1 |> Enum.map(&elem(&1, 0)) |> inspect()}
  """
  def solve_part_1(input) do
    map = Grid.new(input)

    count_squares_by(map, fn corners, _size ->
      if Enum.all?(corners, &(Map.get(map, &1) == "#")),
        do: 1,
        else: 0
    end)
  end

  @test_inputs_part_2 [
    {1,
     """
     #...#
     .....
     .....
     .....
     #...#
     """},
    {1,
     """
     .#...
     ....#
     .....
     #....
     ...#.
     """},
    {1,
     """
     ..#..
     .....
     #...#
     .....
     ..#..
     """},
    {1,
     """
     ....#..
     .......
     #......
     .......
     ......#
     .......
     ..#....
     """},
    {6,
     """
     #..#..#
     .......
     .......
     #..#..#
     .......
     .......
     #..#..#
     """},
    {6,
     """
     ..#....
     ....#..
     .#....#
     ...#...
     #....#.
     ..#....
     ....#..
     """},
    {5,
     """
     #.###
     .##.#
     ##.##
     .#.#.
     .##.#
     """},
    {196,
     """
     #######
     #######
     #######
     #######
     #######
     #######
     #######
     """}
  ]

  @doc """
  iex> Enum.map(#{@test_inputs_part_2 |> Enum.map(&elem(&1, 1)) |> inspect()}, &solve_part_2/1)
  #{@test_inputs_part_2 |> Enum.map(&elem(&1, 0)) |> inspect()}
  """
  def solve_part_2(input) do
    map = Grid.new(input)

    count_squares_by(map, fn corners, size ->
      0..(size - 1)
      |> Enum.map(&rotate(corners, &1))
      |> Enum.count(fn corners -> Enum.all?(corners, &(Map.get(map, &1) == "#")) end)
    end)
  end

  defp count_squares_by(map, fun) do
    {width, height} = Grid.dimensions(map)
    max_size = min(width, height)

    for size <- 1..(max_size - 1),
        x <- 0..(width - size),
        y <- 0..(height - size) do
      corners = [
        {x, y},
        {x, y + size},
        {x + size, y},
        {x + size, y + size}
      ]

      fun.(corners, size)
    end
    |> Enum.sum()
  end

  defp rotate([{left, top}, {left, bottom}, {right, top}, {right, bottom}], amount) do
    [
      {left + amount, top},
      {left, bottom - amount},
      {right, top + amount},
      {right - amount, bottom}
    ]
  end
end
