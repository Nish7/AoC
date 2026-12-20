package main

import "../util"
import "core:fmt"
import "core:math"
import "core:slice"
import "core:strconv"
import "core:strings"

// given a graph, output a graph of all the outer layer removed
// based on the adjency count of 2 or 3
remove_layer :: proc(graph: map[int][dynamic]int, layer_num: int) -> map[int][dynamic]int {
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

	outer := remove_layer(adj_list, 0)
	lyer_num := 1
	for len(outer) != 1 {
		outer = remove_layer(outer, lyer_num)
		lyer_num += 1
	}

	for k in outer {return k}
	return -1
}

solution_b :: proc(graph: ^map[int][]int) -> int {
	adj_list := parse_adjlist(graph)
	lengraph := int(math.sqrt(f64(len(adj_list))))
    used: map[int]bool

	grid := make([dynamic][dynamic]int, lengraph)
	for &row in grid {
		row = make([dynamic]int, lengraph)
	}

	backtrack(0, 0, &grid, &adj_list, &used)
	return 0
}

RED   :: "\x1b[31m"
RESET :: "\x1b[0m"
print_grid :: proc(grid: ^[dynamic][dynamic]int, highlight: ..int) {
	ox, oy := 10, 20 

	for row in grid {
		for n in row {
			if slice.contains(highlight, n) {
				fmt.printf("%s%5d%s", RED, n, RESET)
			} else {
				fmt.printf("%5d", n)
			}
		}
		fmt.println()
	}

	for row, y in grid {
		for n, x in row {
			if slice.contains(highlight, n) {
				fmt.printf("%s%d%s at %d,%d\n", RED, n, RESET, x + ox, y + oy)
			}
		}
	}
}

backtrack :: proc(x: int, y: int, grid: ^[dynamic][dynamic]int, adjlist: ^map[int][dynamic]int, used: ^map[int]bool) -> bool {
	for k in adjlist {
        if used[k] { continue }
		// case 1: corner
		if x == 0 && y == 0 && len(adjlist[k]) != 2 {continue}

		// case 2: edge left (non-corner)
		if x > 0 && y == 0 && (len(adjlist[k]) != 3 && len(adjlist[k]) != 2 || !check_nbr(grid[x - 1][y], k, adjlist)) {
			continue
		}

		// case 3: edge top
		if x == 0 && y > 0 && (len(adjlist[k]) != 3 && len(adjlist[k]) != 2 || !check_nbr(grid[x][y - 1], k, adjlist)) {
			continue
		}

		// case 4: middle
		if y > 0 && x > 0 && (!check_nbr(grid[x][y - 1], k, adjlist) || !check_nbr(grid[x - 1][y], k, adjlist)) {
			continue
		}

		grid[x][y] = k
        used[k] = true
		if x == len(grid) - 1 && y == len(grid[0]) - 1 {
            check_orient(grid)
            return true
        }

		nx := x
		ny := y + 1
		if ny >= len(grid) {
			ny = 0
			nx += 1
		}

		if backtrack(nx, ny, grid, adjlist, used) { return true }
		grid[x][y] = 0
        used[k] = false
	}

    return false
}

check_nbr :: proc(value: int, key: int, adjlist: ^map[int][dynamic]int) -> bool {
	for v in adjlist[key] {
		if v == value {return true}
	}
	return false
}

mirror :: proc(grid: ^[dynamic][dynamic]int) {
	for &row in grid {
		slice.reverse(row[:])
	}
}

rotate :: proc(grid: ^[dynamic][dynamic]int) {
	size := len(grid)
	for y in 0 ..< size {
		for x in y + 1 ..< size {
			grid[y][x], grid[x][y] = grid[x][y], grid[y][x]
		}
	}
	mirror(grid)
}

find :: proc(grid: ^[dynamic][dynamic]int, id: int) -> (x, y: int) {
	for row, ry in grid {
		for n, rx in row {
			if n == id {return rx, ry}
		}
	}
	return -1, -1
}

check_orient :: proc(grid: ^[dynamic][dynamic]int) {
	ids := []int{1, 2, 3, 2026}
	want_x, want_y := 47, 30 

	for flip in 0 ..< 2 {
		for turn in 0 ..< 4 {
			x1, y1 := find(grid, 1)
			ox, oy := want_x - x1, want_y - y1

			fmt.printf("flip=%d turn=%d shift=%d,%d\n", flip, turn * 90, ox, oy)

			for id in ids {
				x, y := find(grid, id)
				fmt.printf("  %4d  gap=(%d, %d)  at %d,%d\n", id, x - x1, y - y1, x + ox, y + oy)
			}

			rotate(grid)
		}
		mirror(grid)
	}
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

parse_adjlist :: proc(graph: ^map[int][]int) -> map[int][dynamic]int {
	adj_list: map[int][dynamic]int
	for k in graph {
		if k not_in adj_list {adj_list[k] = nil}
		for el in graph[k] {
			if el not_in adj_list {adj_list[el] = nil}
			append(&adj_list[k], el)
			append(&adj_list[el], k)
		}
	}

	return adj_list
}

main :: proc() {
	contents := util.read_file("input.txt")
	graph := parse_graph(contents)
	sol := solution_b(&graph)
	// fmt.println(sol)
}
