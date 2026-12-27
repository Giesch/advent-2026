app [main!] { shared: "../shared/package.roc" }

import shared.Util

import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	program = parse_input(puzzle_input)?

	part_one = solve_part_one(program)
	echo!("Part One: ${part_one.to_str()}\n")

	part_two = solve_part_two(program)
	echo!("Part Two: ${part_two.to_str()}\n")

	Ok({})
}

parse_input : Str -> Try(List(RainbowIndex), _)
parse_input = |input|
	input.trim().to_utf8().map_try(RainbowIndex.from_char)

## a mod 6 integer version of 'roygbv'
RainbowIndex := U8.{
	is_eq : _
	to_hash : _

	from_char : U8 -> Try(RainbowIndex, _)
	from_char = |ch| {
		i = match ch {
			'r' => 0
			'o' => 1
			'y' => 2
			'g' => 3
			'b' => 4
			'v' => 5

			_ => return Err(InvalidColorChar)
		}

		Ok(RainbowIndex.(i))
	}

	distance : RainbowIndex, RainbowIndex -> U64
	distance = |RainbowIndex.(left), RainbowIndex.(right)| {
		match left.order_relative_to(right) {
			Before => (right - left).to_u64()
			# full rotation
			Same => 6
			# wrap around
			After => (6 - left + right).to_u64()
		}
	}
}

solve_part_one : List(RainbowIndex) -> U64
solve_part_one = |program| {
	var $current = RainbowIndex.(0)
	var $total_distance = 0

	for color in program {
		distance = $current.distance(color)
		$total_distance = $total_distance + distance
		$current = color
	}

	$total_distance
}

expect "roygbv" |> parse_input()? |> solve_part_one
	== 11
expect "vbgyor" |> parse_input()? |> solve_part_one
	== 30
expect "vvvvvv" |> parse_input()? |> solve_part_one
	== 35

expect puzzle_input |> parse_input()? |> solve_part_one
	== 3604

solve_part_two : List(RainbowIndex) -> U64
solve_part_two = |program| {
	# apparently you can just sort it instead of doing this 😥

	var $current = RainbowIndex.(0)
	var $total_distance = 0
	var $color_counts = Util.frequencies(program)

	for _instruction in 0..<program.len() {
		current = $current
		best_color = $color_counts.to_list()
			.keep_oks(|(color, count)| if (count > 0) Ok(color) else Err(Empty))
			.sort_by_reversed(|color| current.distance(color))
			.first() ?? crash "ran out of colors"

		$color_counts->update(
			best_color,
			|found| match found {
				Ok(val) if val > 1 => Ok(val - 1)
				Ok(_one) => Err(Missing)
				Err(Missing) => crash "used a missing color"
			},
		)

		distance = $current.distance(best_color)
		$total_distance = $total_distance + distance
		$current = best_color
	}

	$total_distance
}

expect "vrvbvg" |> parse_input()? |> solve_part_two
	== 33
expect "groovyyoyo" |> parse_input()? |> solve_part_two
	== 55
expect "roygbvroygbvroygbv" |> parse_input()? |> solve_part_two
	== 103

expect puzzle_input |> parse_input()? |> solve_part_two
	== 5965
