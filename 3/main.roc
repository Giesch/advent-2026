import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	input = parse_input(puzzle_input)?

	part_one = solve_part_one(input)
	echo!("Part One: ${part_one.to_str()}\n")

	part_two = solve_part_two(input)
	echo!("Part Two: ${part_two.to_str()}\n")

	Ok({})
}

Grid : List(List(Cell))

Cell := [Tree, Ground].{
	is_eq : _

	parse : U8 -> Try(Cell, _)
	parse = |input| match input {
		'#' => Ok(Tree)
		'.' => Ok(Ground)
		other => Err(InvalidCell(other))
	}
}

parse_input : Str -> Try(Grid, _)
parse_input = |input|
	input.trim().split_on("\n")
		.map_try(|line| line.to_utf8().map_try(Cell.parse))

solve_part_one : Grid -> U64
solve_part_one = |grid| {
	rows_of_pairs = {
		var $tops = []

		for row in grid {
			trees = row
				.map_with_index(|c, i| if (c == Tree) Ok(i) else Err(Ground))
				.keep_oks(|try| try)

			var $pairs = []
			for i in 0..<(trees.len().minus_saturated(1)) {
				for j in (i + 1)..<trees.len() {
					left = trees.get(i) ?? crash "unreachable"
					right = trees.get(j) ?? crash "unreachable"
					$pairs = $pairs.append((left, right))
				}
			}

			$tops = $tops.append($pairs)
		}

		$tops
	}

	var $squares = []
	for (top, tops) in rows_of_pairs.iter().with_index() {
		for (left, right) in tops {
			width = right - left
			bottom = top + width
			match rows_of_pairs.get(bottom) {
				Err(OutOfBounds) => {}
				Ok(bottoms) => if bottoms.contains((left, right)) {
					$squares = $squares.append({ top, bottom, left, right })
				}
			}
		}
	}

	$squares.len()
}

Coord : (U64, U64) # row, col

Square : (Coord, Coord, Coord, Coord)

solve_part_two : Grid -> U64
solve_part_two = |grid| {
	grid_has_tree_at : Coord -> Bool
	grid_has_tree_at = |(r, c)|
		grid.get(r).map_ok(|row| row.get(c) == Ok(Tree)) ?? False

	all_initial_pairs : Coord -> List((Coord, Coord))
	all_initial_pairs = |upper_left| {
		var $pairs = []
		for r in upper_left.0..<grid.len() {
			for c in (upper_left.1 + 1)..<grid.len() { # assumes a square grid
				if grid_has_tree_at((r, c)) {
					$pairs = $pairs.append((upper_left, (r, c)))
				}
			}
		}

		$pairs
	}

	potential_square_for_pair : (Coord, Coord) -> Try(Square, _)
	potential_square_for_pair = |(upper_left, upper_right)| {
		run = upper_right.0 - upper_left.0
		fall = upper_right.1 - upper_left.1

		if (fall > upper_right.0) return Err(OOB)
		lower_right = (upper_right.0 - fall, upper_right.1 + run)

		if (fall > upper_left.0) return Err(OOB)
		lower_left = (upper_left.0 - fall, upper_left.1 + run)

		Ok((upper_left, upper_right, lower_left, lower_right))
	}

	present_in_grid : Square -> Bool
	present_in_grid = |(ul, ur, ll, lr)|
		[ul, ur, ll, lr].all(grid_has_tree_at)

	var $square_count = 0.U64
	for (r, row) in grid.iter().with_index() {
		for c in 0..<row.len() {
			cell = row.get(c) ?? crash "unreachable"

			if cell == Tree {
				new_squares =
					all_initial_pairs((r, c))
						.keep_oks(potential_square_for_pair)
						.keep_if(present_in_grid)
						.len()

				$square_count = $square_count + new_squares
			}
		}
	}

	$square_count
}

## part 1 test helper
contains_squares : Str, U64 -> Try(Bool, _)
contains_squares = |input, n| {
	squares = input |> parse_input()? |> solve_part_one
	Ok(squares == n)
}

expect
	\\#...#
	\\.....
	\\.....
	\\.....
	\\#...#
		|> contains_squares(1)?

expect
	\\.#..#
	\\.....
	\\.....
	\\.#..#
	\\.....
		|> contains_squares(1)?

expect
	\\.....
	\\.....
	\\.##..
	\\.##..
	\\.....
		|> contains_squares(1)?

expect
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#
		|> contains_squares(1)?

expect
	\\#..#
	\\.##.
	\\.##.
	\\#..#
		|> contains_squares(2)?

expect
	\\#...#
	\\.....
	\\..#.#
	\\.....
	\\#.#.#
		|> contains_squares(2)?

expect
	\\#...#..
	\\.......
	\\..#...#
	\\.......
	\\#...#..
	\\.......
	\\..#...#
		|> contains_squares(2)?

expect
	\\.##..
	\\.##.#
	\\.....
	\\#.##.
	\\..##.
		|> contains_squares(2)?

expect
	\\#.#.#
	\\.....
	\\#.#.#
	\\.....
	\\#.#.#
		|> contains_squares(5)?

expect
	\\#####
	\\#####
	\\#####
	\\#####
	\\#####
		|> contains_squares(30)?

expect puzzle_input
	|> contains_squares(322)?

## part 2 test helper
contains_rotated_squares : Str, U64 -> Try(Bool, _)
contains_rotated_squares = |input, n| {
	squares = input |> parse_input()? |> solve_part_two
	Ok(squares == n)
}

expect
	\\#...#
	\\.....
	\\.....
	\\.....
	\\#...#
		|> contains_rotated_squares(1)?

expect
	\\.#...
	\\....#
	\\.....
	\\#....
	\\...#.
		|> contains_rotated_squares(1)?

expect
	\\..#..
	\\.....
	\\#...#
	\\.....
	\\..#..
		|> contains_rotated_squares(1)?

expect
	\\....#..
	\\.......
	\\#......
	\\.......
	\\......#
	\\.......
	\\..#....
		|> contains_rotated_squares(1)?

expect
	\\#..#..#
	\\.......
	\\.......
	\\#..#..#
	\\.......
	\\.......
	\\#..#..#
		|> contains_rotated_squares(6)?

expect
	\\..#....
	\\....#..
	\\.#....#
	\\...#...
	\\#....#.
	\\..#....
	\\....#..
		|> contains_rotated_squares(6)?

expect
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#
		|> contains_rotated_squares(5)?

expect
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
		|> contains_rotated_squares(196)?

expect puzzle_input
	|> contains_rotated_squares(1281)?
