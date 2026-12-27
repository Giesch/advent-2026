import "./input.txt" as puzzle_input : Str

main! : List(Str) => Try({}, _)
main! = |_args| {
	graph = Graph.parse(puzzle_input)?

	part_one = solve_part_one(graph)?
	echo!("Part One: ${part_one.to_str()}\n")

	Ok({})
}

Graph := {
	nodes : Set(U64),
	edges : Set((U64, U64)),
}.{
	parse : Str -> Try(Graph, _)
	parse = |input| {
		var $nodes = Set.empty()
		var $edges = Set.empty()

		lines = input.trim().split_on("\n")
		for line in lines {
			{ before: left, after: right } = line.split_first("-")?
			from = U64.from_str(left)?
			to = right.split_on(",").map_try(U64.from_str)?

			$nodes->insert(from)
			for to_node in to {
				$nodes->insert(to_node)

				# always sort edges on insert
				edge = if (from < to_node) (from, to_node) else (to_node, from)
				$edges->insert(edge)
			}
		}

		Ok({ nodes: $nodes, edges: $edges })
	}

	border_nodes : Graph -> Set(U64)
	border_nodes = |graph| {
		is_border = |node| {
			edges_out = graph.edges
				.keep_if(|(from, to)| from == node or to == node)
				.len()
			edges_out < 4
		}

		graph.nodes.keep_if(is_border)
	}

	neighbors : Graph, U64 -> Set(U64)
	neighbors = |graph, node| {
		edge_to_neighbor : (U64, U64) -> Try(U64, [NotNeighbor])
		edge_to_neighbor = |(from, to)|
			if (from == node)
				Ok(to)
			else if (to == node)
				Ok(from)
			else
				Err(NotNeighbor)

		graph.edges.iter().keep_oks(edge_to_neighbor).collect()
	}
}

solve_part_one : Graph -> Try(U64, _)
solve_part_one = |graph| {
	# crawl inwards from the border until only one node remains
	var $border_nodes = graph.border_nodes()
	var $just_added = $border_nodes
	while $border_nodes.len() + 1 < graph.nodes.len() {
		border_nodes = $border_nodes
		new_neighbors = $just_added
			.join_map(
				|border_node| graph
					.neighbors(border_node)
					.keep_if(|b| !border_nodes.contains(b)),
			)

		$border_nodes->union(new_neighbors)
		$just_added = new_neighbors
	}

	border_nodes = $border_nodes
	graph.nodes.iter()
		.keep_if(|n| !border_nodes.contains(n))
		.first()
}

example =
	\\7-8
	\\6-9,8
	\\1-4,6
	\\5-7,6,2
	\\9-2,4
	\\3-1
	\\8-3

expect example
	|> Graph.parse()?
	|> solve_part_one()?
	== 6

expect puzzle_input
	|> Graph.parse()?
	|> solve_part_one()?
	== 972

# The light with ID 1 goes at coordinates 47,30.
# The light with ID 2 goes at coordinates 29,59.
# The light with ID 3 goes at coordinates 56,35.
#
# Once the lighting system is correctly positioned, what are the coordinates of the light with ID 2026?

known_coordinates = Dict.from_list([
	(1, (47, 30)),
	(2, (29, 59)),
	(3, (56, 35)),
])

target = 2026

solve_part_two : Graph -> Try(U64, _)
solve_part_two = |_graph|
	# TODO
	# need to create an oriented grid,
	# or find an oriented path from a known start to the target,
	# to find its coordinates
	crash "TODO"
