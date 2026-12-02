item.Eq : where [item.is_eq : item, item -> Bool]

item.Hash : where [item.to_hash : item, Hasher -> Hasher]

Util :: [].{
	frequencies : List(item) -> Dict(item, U64)
		where [item.Eq, item.Hash]
	frequencies = |items| {
		increment = |found| found.map_ok(|count| count + 1).on_err(|_| Ok(1))

		items.fold(Dict.empty(), |counts, item| counts.update(item, increment))
	}
}
