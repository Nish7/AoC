package main

import "../util"
import "core:fmt"
import "core:strings"

get_index :: proc(chr: rune) -> int {
	// 0 1 2 3 4 5
	// r o y g b v
	switch chr {
	case 'r':
		return 0
	case 'o':
		return 1
	case 'y':
		return 2
	case 'g':
		return 3
	case 'b':
		return 4
	case 'v':
		return 5
	case:
		fmt.println("unknown")
	}
	return -1
}

sol2 :: proc(input: string) -> int {
	freq := make(map[rune]int)

	for ch in input {freq[ch] += 1
	}

	charc := [6]rune{'r', 'v', 'b', 'g', 'y', 'o'}
	res := strings.builder_make()
	defer strings.builder_destroy(&res)

	for ch in charc {
		for i in 0 ..< freq[ch] {
			strings.write_rune(&res, ch)
		}
	}

	text := strings.to_string(res)
	return sol(text)
}

sol :: proc(input: string) -> int {
	dist := 0
	curr_state := get_index('r')
	input := strings.trim_space(input)

	for ch in input {
		ch_idx := get_index(ch)
		if ch_idx == curr_state {
			dist += 6
		} else {
			travel := ch_idx - curr_state
			dist += travel %% 6
			curr_state = ch_idx
		}
	}

	return dist
}

main :: proc() {
	test_content := util.read_file("input.txt")
	defer delete(test_content)
	fmt.println(sol(test_content))
	fmt.println(sol2(test_content))
}
