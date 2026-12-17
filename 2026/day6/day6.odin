package main

import "../util"
import "core:fmt"
import "core:strconv"
import "core:strings"

// given a graph, output a graph of all the outer layer removed
// based on the adjency count of 2 or 3
remove_layer :: proc(graph: map[int][dynamic]int) -> map[int][dynamic]int {
	// find all nodes to remove
	removed_list: map[int]bool
	for k in graph {
		adj := graph[k]
		if len(adj) == 2 || len(adj) == 3 {
			removed_list[k] = true
		}
	}

	// filter out removed the node
	adj_list: map[int][dynamic]int
	for k in graph {
		if k in removed_list {continue}
		if (k not_in adj_list) {adj_list[k] = nil}
		for el in graph[k] {
			if el in removed_list {continue}
			append(&adj_list[k], el)
		}
	}

	return adj_list
}

solution :: proc(graph: ^map[int][]int) -> int {
	adj_list: map[int][dynamic]int

	// build the adjancey lis
	for k in graph {
		if k not_in adj_list {adj_list[k] = nil}
		for el in graph[k] {
			if el not_in adj_list {adj_list[el] = nil}
			append(&adj_list[k], el)
			append(&adj_list[el], k)
		}
	}
    
	outer := remove_layer(adj_list)
	for len(outer) != 1 { 
        outer = remove_layer(outer) 
    }

    for k in outer { return k }
    return -1
}

parse_graph :: proc(input: string) -> map[int][]int {
	split_line := strings.split_lines(input)
	m := make(map[int][]int)
	for line in split_line {
		if (line == "") {continue}
		split_dash := strings.split(line, "-")
		split_comma := strings.split(split_dash[1], ",")

		list: [dynamic]int
		for v in split_comma {
			n, _ := strconv.parse_int(v)
			append(&list, n)

			if n not_in m {
				m[n] = nil
			}
		}

		n, _ := strconv.parse_int(split_dash[0])
		m[n] = list[:]
	}

	return m
}

main :: proc() {
	contents := util.read_file("input.txt")
	graph := parse_graph(contents)
	sol := solution(&graph)
	fmt.println(sol)
}
