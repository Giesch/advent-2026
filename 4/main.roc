import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	_input = parse_input(puzzle_input)

	# part_one = solve_part_one(input)
	# echo!("Part One: ${part_one.to_str()}\n")

	# part_two = solve_part_two(input)
	# echo!("Part Two: ${part_two.to_str()}\n")

	Ok({})
}

parse_input : Str -> Try(List(List(DamagedColor)), _)
parse_input = |input|
	input.trim().split_on("\n")
		.map_try(|line| line.to_utf8().map_try(Color.from_char))

DamagedColor : Try(Color, [Damaged])

Color := [Red, Orange, Yellow, Green, Blue, Violet].{
	is_eq : _

	all = [Red, Orange, Yellow, Green, Blue, Violet]

	from_char : U8 -> Try(DamagedColor, [InvalidColor(U8)])
	from_char = |ch| match ch {
		'r' => Ok(Ok(Red))
		'o' => Ok(Ok(Orange))
		'y' => Ok(Ok(Yellow))
		'g' => Ok(Ok(Green))
		'b' => Ok(Ok(Blue))
		'v' => Ok(Ok(Violet))

		'?' => Ok(Err(Damaged))

		other => Err(InvalidColor(other))
	}
}

shortest_repeated_prefix : List(Color) -> U64
shortest_repeated_prefix = |colors| {
	check_prefix : List(Color) -> Bool
	check_prefix = |prefix| {
		for c in 0..<colors.len() {
			p = c.mod_by(prefix.len())
			actual = colors.get(c) ?? crash "unreachable"
			expected = prefix.get(p) ?? crash "unreachable"
			if (actual != expected) return False
		}

		True
	}

	for len in 1..<colors.len() {
		prefix = colors.take_first(len)
		if (check_prefix(prefix)) return len
	}

	0
}

expect {
	sequence = "rgbrgbrgbr".to_utf8().keep_oks(Color.from_char).keep_oks(|dc| dc)
	shortest_repeated_prefix(sequence) == 3
}

# shortest_possible_repeated_prefix : List(DamagedColor) -> U64
