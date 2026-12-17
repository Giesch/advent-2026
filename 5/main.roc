import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	Ok({})
}

Digit := U8.{
	from_numeral : Numeral -> Try(Digit, [InvalidNumeral(Str)])
	from_numeral = |num| {
		if num.digits_after_pt_count() > 0 {
			return Err(InvalidNumeral("a Digit cannot have a floating point"))
		}

		if num.is_negative() {
			return Err(InvalidNumeral("a Digit cannot be negative"))
		}

		digit = match num.digits_before_pt() {
			[] => 0
			[d] if d <= 9 => d
			_ => return Err(InvalidNumeral("a Digit must be between 0 and 9"))
		}

		Ok(Digit.(digit))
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
