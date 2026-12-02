import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	input = parse_input(puzzle_input)?

	part_one = solve_part_one(input)?
	echo!("Part One: ${part_one.to_str()}\n")

	part_two = solve_part_two(input)?
	echo!("Part Two: ${part_two.to_str()}\n")

	Ok({})
}

parse_input : Str -> Try(List(U64), _)
parse_input = |input|
	input.trim().split_on("\n").map_try(U64.from_str)

solve_part_one : List(U64) -> Try(U64, _)
solve_part_one = |ids| {
	ids_to_counts = frequencies(ids)
	ids_to_counts.to_list().sort_by_reversed(|entry| entry.1)
		|> product_of_first_three
}

solve_part_two : List(U64) -> Try(U64, _)
solve_part_two = |ids| {
	ids_to_counts = frequencies(ids)
	ids_to_counts.to_list().sort_by(|entry| entry.1)
		|> product_of_first_three
}

item.Eq : where [item.is_eq : item, item -> Bool]

item.Hash : where [item.to_hash : item, Hasher -> Hasher]

frequencies : List(item) -> Dict(item, U64) where [item.Eq, item.Hash]
frequencies = |ids| {
	increment = |found| found.map_ok(|v| v + 1).on_err(|_| Ok(1))
	update_counts = |counts, item| counts.update(item, increment)

	ids.fold(Dict.empty(), update_counts)
}

product_of_first_three : List((U64, U64)) -> Try(U64, [IterWasEmpty])
product_of_first_three = |entries|
	entries.map(|entry| entry.0).take_first(3).iter().product()

test_example =
	\\57
	\\57
	\\55
	\\57
	\\76
	\\78
	\\57
	\\45
	\\43
	\\78
	\\43
	\\76
	\\43
	\\78
	\\57
	\\45
	\\57
	\\76
	\\43
	\\43
	\\76

expect {
	ids = parse_input(test_example)?
	answer = solve_part_one(ids)?

	answer == 186276
}

expect {
	ids = parse_input(test_example)?
	answer = solve_part_two(ids)?

	answer == 193050
}

expect parse_input(puzzle_input)? |> solve_part_one()?
	== 36376469

expect parse_input(puzzle_input)? |> solve_part_two()?
	== 284762202
