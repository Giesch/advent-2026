import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	input = parse_input(puzzle_input)?

	part_one = solve_part_one(input)
	echo!("Part One: ${part_one.to_str()}\n")

	# part_two = solve_part_two(input)
	# echo!("Part Two: ${part_two.to_str()}\n")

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

# # FIXME this passes but is wrong (too low)
# expect
# 	puzzle_input
# 		|> parse_input()?
# 		|> solve_part_one
# 		== 7242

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
	check_prefix : List(Color) -> Bool
	check_prefix = |prefix| {
		for c in 0..<colors.len() {
			p = c.mod_by(prefix.len())
			expected = prefix.get(p) ?? crash "unreachable"
			damaged_color = colors.get(c) ?? crash "unreachable"
			match damaged_color {
				Ok(actual) if (actual != expected) =>
					return False
				Ok(_) => {}
				Err(Damaged) => {}
			}
		}

		True
	}

	# TODO there has to be a more efficient way to do this
	# even if it's just caching
	for len in 1..<colors.len() {
		damaged_prefix = colors.take_first(len)
		for prefix in possible_variants(damaged_prefix) {
			if (check_prefix(prefix)) return len
		}
	}

	0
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

possible_variants : List(DamagedColor) -> List(List(Color))
possible_variants = |sequence| {
	var $variants = [[]]

	for damaged_color in sequence {
		next_options = damaged_color.map_ok(List.single) ?? Color.all

		var $new_variants = []
		for option in next_options {
			for existing_variant in $variants {
				new_variant = existing_variant.append(option)
				$new_variants = $new_variants.append(new_variant)
			}
		}

		$variants = $new_variants
	}

	$variants
}

expect possible_variants([]) == [[]]
expect possible_variants([Err(Damaged)]) == [
	[Red],
	[Orange],
	[Yellow],
	[Green],
	[Blue],
	[Violet],
]
expect possible_variants([Ok(Red), Err(Damaged)]) == [
	[Red, Red],
	[Red, Orange],
	[Red, Yellow],
	[Red, Green],
	[Red, Blue],
	[Red, Violet],
]
expect possible_variants([Err(Damaged), Ok(Red)]) == [
	[Red, Red],
	[Orange, Red],
	[Yellow, Red],
	[Green, Red],
	[Blue, Red],
	[Violet, Red],
]
