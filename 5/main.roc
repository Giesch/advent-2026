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

Digit := U8.{
	is_eq : _
	to_hash : _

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

	from_char : U8 -> Try(Digit, _)
	from_char = |ch|
		if (ch >= '0' and ch <= '9')
			Ok(Digit.((ch - '0')))
		else
			Err(InvalidDigit(ch))

	expect from_char('0') == Ok(0)
	expect from_char('9') == Ok(9)

	value : Digit -> U64
	value = |Digit.(val)| val.to_u64()
}

Button := [
	PushDigit(Digit),
	Multiply(Digit),
	Divide(Digit),
	ReplaceDigits(Digit, Digit),
	Octalize,
	Backspace,
].{
	is_eq : _
	to_hash : _

	parse : Str -> Try(Button, _)
	parse = |str| {
		if (str == "[oct]") return Ok(Octalize)

		if (str == "[bksp]") return Ok(Backspace)

		match str.to_utf8() {
			['[', ch, ']'] =>
				Ok(PushDigit(Digit.from_char(ch)?))
			['[', '*', ch, ']'] =>
				Ok(Multiply(Digit.from_char(ch)?))
			['[', '/', ch, ']'] =>
				Ok(Divide(Digit.from_char(ch)?))
			['[', l, '-', '>', r, ']'] =>
				Ok(ReplaceDigits(Digit.from_char(l)?, Digit.from_char(r)?))

			other => Err(InvalidButton(other))
		}
	}
}

Screen := List(Digit).{
	is_eq : _
	to_hash : _

	zero : Screen
	zero = Screen.([0])

	width : Screen -> U64
	width = |Screen.(digits)| digits.len()

	value : Screen -> U64
	value = |Screen.(digits)| {
		init = { mul: 1.U64, val: 0.U64 }

		step = |digit, { mul, val }| {
			mul: mul * 10,
			val: val + mul * digit.value(),
		}

		digits.fold_rev(init, step).val
	}

	expect value(Screen.([0])) == 0
	expect value(Screen.([1, 0])) == 10
	expect value(Screen.([0, 1, 0])) == 10
	expect value(Screen.([2, 0, 0])) == 200

	from_value : U64 -> Screen
	from_value = |val|
		Screen.(to_digits({ val, base: 10 }))

	octalize : Screen -> Screen
	octalize = |screen|
		Screen.(to_digits({ val: screen.value(), base: 8 }))

	expect Screen.([1, 2, 3]).octalize() == Screen.([1, 7, 3])
	expect Screen.([1, 7, 3]).octalize() == Screen.([2, 5, 5])

	push_button : Screen, Button -> Screen
	push_button = |screen, button| match button {
		PushDigit(digit) => {
			if screen == Screen.zero {
				return Screen.([digit])
			}

			Screen.(digits) = screen
			Screen.(digits.append(digit))
		}

		Multiply(digit) => Screen.from_value(screen.value() * digit.value())
		Divide(digit) => Screen.from_value(screen.value() / digit.value())

		ReplaceDigits(l, r) => {
			Screen.(digits) = screen
			Screen.(digits.map(|d| if (d == l) r else d))
		}

		Octalize => screen.octalize()

		Backspace => {
			Screen.(digits) = screen
			match digits.drop_last(1) {
				[] => Screen.zero
				ds => Screen.(ds)
			}
		}
	}
}

to_digits : { val : U64, base : U8 } -> List(Digit)
to_digits = |{ val, base }| {
	var $value = val
	var $digits = []

	while $value > 0 {
		d = $value.mod_by(base.to_u64())
		$value = ($value - d) / base.to_u64()

		digit = Digit.(d.to_u8_wrap())
		$digits = $digits.append(digit)
	}

	if ($digits.is_empty()) return [0]

	$digits.rev()
}

expect to_digits({ val: 0, base: 10 }) == [0]
expect to_digits({ val: 10, base: 10 }) == [1, 0]
expect to_digits({ val: 100, base: 10 }) == [1, 0, 0]

parse_input : Str -> Try(List(Button), _)
parse_input = |input|
	input.trim().split_on(" ").map_try(Button.parse)

solve_part_one : List(Button) -> U64
solve_part_one = |buttons| {
	## whether a button can initiate a chain by changing a zero to a non-zero
	opening_move : Button -> Bool
	opening_move = |button| match button {
		PushDigit(_) => True
		ReplaceDigits(0, _) => True
		_ => False
	}

	opening_moves = buttons.keep_if(opening_move)

	var $paths = opening_moves.map(
		|button| {
			screen = Screen.zero.push_button(button)
			([button], screen)
		},
	)
	var $states = $paths.map(|(_path, screen)| screen) |> Set.from_list

	for _additional_step in 1..<3 {
		expand_button_chain : (List(Button), Screen) -> List((List(Button), Screen))
		expand_button_chain = |(path, screen)|
			buttons.map(|button| (path.append(button), screen.push_button(button)))

		$paths = $paths.join_map(expand_button_chain)
		$states = $paths.map(|(_path, screen)| screen) |> Set.from_list
	}

	$states.iter().map(Screen.value).sum()
}

example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

expect example
	|> parse_input()?
	== [
		PushDigit(9),
		Multiply(9),
		Divide(2),
		ReplaceDigits(1, 9),
		Octalize,
		Backspace,
	]

expect example
	|> parse_input()?
	|> solve_part_one
	== 4268

solve_part_two : List(Button) -> U64
solve_part_two = |buttons| {
	## whether a button can initiate a chain by changing a zero to a non-zero
	opening_move : Button -> Bool
	opening_move = |button| match button {
		PushDigit(_) => True
		ReplaceDigits(0.Digit, _) => True
		_ => False
	}

	$states : Set(Screen)
	var $states = buttons
		.keep_if(opening_move)
		.map(|button| Screen.zero.push_button(button))
		|> Set.from_list

	push_all_the_buttons = |screen|
		buttons.map(|button| screen.push_button(button))

	var $last_count = 0.U64
	while $states.len() > $last_count {
		$last_count = $states.len()

		# TODO replace this with Iter.join_map on newer roc compiler
		$states = $states.to_list()
			.join_map(push_all_the_buttons)
			.keep_if(|screen| screen.width() <= 4)
			|> Set.from_list
	}

	$states.iter().map(Screen.value).sum()
}

expect example
	|> parse_input()?
	|> solve_part_two
	== 35332647
