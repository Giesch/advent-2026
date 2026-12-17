import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	Ok({})
}

Digit := U8.{
	from_numeral : Numeral -> Try(Digit, [InvalidNumeral(Str)])
	from_numeral = |num| {
		crash "TODO"
	}
}

Button := [
	PushDigit(Digit),
	Multiply(Digit),
	Divide(Digit),
	ReplaceDigits(Digit, Digit),
	Octalize,
].{
	parse : Str -> Try(Button, _)
	parse = |_str| Ok(PushDigit(0.Digit))
}

solve_part_one : List(Button) -> U64
solve_part_one = |_buttons|
	0

example =
	\\[9] [*9] [/2] [1->9] [oct] [bksp]
