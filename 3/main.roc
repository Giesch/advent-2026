import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	input = parse_input(puzzle_input)?

	part_one = solve_part_one(input)
	echo!("Part One: ${part_one.to_str()}\n")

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
