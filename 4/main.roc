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

parse_input : Str -> Try(List(List(DamagedColor)), _)
parse_input = |input|
	input.trim().split_on("\n")
		.map_try(|line| line.to_utf8().map_try(Color.from_char))

solve_part_one : List(List(DamagedColor)) -> U64
solve_part_one = |barcodes|
	barcodes.map(shortest_repeated_prefix).sum()

expect
	\\rgbrgbrgbr
	\\?rv
	\\o??v???y
	\\??bg?v??
	\\??b?????
	\\???
		|> parse_input()?
		|> solve_part_one
		== 16

expect puzzle_input
	|> parse_input()?
	|> solve_part_one
	== 7984

solve_part_two : List(List(DamagedColor)) -> U64
solve_part_two = |barcodes|
	barcodes.join() |> shortest_repeated_prefix

expect
	\\rro??
	\\?g
	\\?g???
	\\??r?????
	\\??g?
	\\??
	\\yy?v?o
	\\???v
	\\b?g??
	\\?y??v?or
	\\????r?o
	\\??
	\\?????
	\\?r??v?r
		|> parse_input()?
		|> solve_part_two
		== 16

expect puzzle_input
	|> parse_input()?
	|> solve_part_two
	== 1999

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

shortest_repeated_prefix : List(DamagedColor) -> U64
shortest_repeated_prefix = |colors| {
	# requires than `len` be less than `colors.len()`
	prefix_len_works : U64 -> Try(Bool, [OutOfBounds])
	prefix_len_works = |len| {
		# check if any index has conflicting requirements
		$requirements : List(DamagedColor)
		var $requirements = List.repeat(Err(Damaged), colors.len())

		for (colors_index, color) in colors.iter().with_index() {
			i = colors_index.mod_by(len)
			requirement = $requirements.get(i)?

			match (requirement, color) {
				(Ok(r), Ok(c)) if r != c => return Ok(False) # mismatch

				(Ok(_), Ok(_)) => {} # matching requirement
				(Err(Damaged), Err(Damaged)) => {} # still wild
				(Ok(_), Err(Damaged)) => {} # set; but no conflict

				(Err(Damaged), Ok(new_requirement)) => {
					$requirements = $requirements.set(i, Ok(new_requirement))?
				}
			}
		}

		Ok(True)
	}

	for len in 1..<colors.len() {
		it_works = prefix_len_works(len) ?? crash "unreachable"
		if (it_works) return len
	}

	colors.len()
}

## test helper
has_shortest_repeated_prefix_of = |input, n| {
	sequence = input.to_utf8().keep_oks(Color.from_char)
	shortest_repeated_prefix(sequence) == n
}

expect "" |> has_shortest_repeated_prefix_of(0)
expect "rgbrgbrgbr" |> has_shortest_repeated_prefix_of(3)
expect "?rv" |> has_shortest_repeated_prefix_of(2)
expect "o??v???y" |> has_shortest_repeated_prefix_of(5)
expect "??bg?v??" |> has_shortest_repeated_prefix_of(4)
expect "??b?????" |> has_shortest_repeated_prefix_of(1)
expect "???" |> has_shortest_repeated_prefix_of(1)
