package main

import "../util"
import "core:fmt"

Pair :: struct {
	x: int,
	y: int,
}

has_point :: proc(grid: [dynamic][dynamic]rune, p: Pair) -> bool {
    return p.x >= 0 && p.x < len(grid) &&
        p.y >= 0 && p.y < len(grid[p.x]) && grid[p.x][p.y] == '#'
}

has_square :: proc(grid: [dynamic][dynamic]rune, a, b, offset: Pair) -> bool {
    c := Pair{x = a.x + offset.x, y = a.y + offset.y}
    d := Pair{x = b.x + offset.x, y = b.y + offset.y}
    return has_point(grid, c) && has_point(grid, d)
}

sol2 :: proc(grid: [dynamic][dynamic]rune) -> int {
    values := get_values(grid)
    defer delete(values)

    squares := 0
    for i in 0..<len(values) {
        for j in i+1..<len(values) {
            a, b := values[i], values[j]
            dx, dy := b.x - a.x, b.y - a.y
            if has_square(grid, a, b, Pair{-dy, dx}) { squares += 1 }
            if has_square(grid, a, b, Pair{dy, -dx}) { squares += 1 }
        }
    }

    return squares / 4 
}

get_values :: proc(grid: [dynamic][dynamic]rune) -> [dynamic]Pair {

	res := make([dynamic]Pair)
	for i in 0 ..< len(grid) {
		for j in 0 ..< len(grid[i]) {
			if (check(i, j, grid)) {
				append(&res, Pair{x = i, y = j})
			}
		}
	}

	return res
}

check :: proc(i: int, j: int, grid: [dynamic][dynamic]rune) -> bool {
	if (grid[i][j] == '#') {return true}
	return false
}

sol :: proc(input: [dynamic][dynamic]rune) -> int {
	sqr := 0

	for i in 0 ..< len(input) {
		for j in 0 ..< len(input[i]) {
			if (!check(i, j, input)) {continue}
			idx := 1
			for i + idx < len(input) && j + idx < len(input[i]) {
				if (check(i + idx, j, input) &&
					   check(i, j + idx, input) &&
					   check(i + idx, j + idx, input)) {
					sqr += 1
				}
				idx += 1
			}

		}
	}

	return sqr
}

main :: proc() {
	test_contents := util.read_file("input.txt")
	grid := util.parse_grid(test_contents)

	defer {
		for row in grid {delete(row)}
		delete(grid)
	}

	defer delete(test_contents)
	fmt.println(sol(grid))
	fmt.println(sol2(grid))
}
