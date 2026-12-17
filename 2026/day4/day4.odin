package main

import "../util"
import "core:fmt"
import "core:strings"

// sample:

// rgbrgbrgbr - 3 - rbg
// ?rv - 2 - rv
// o??v???y - 5 - ocyvo - ocyvoocyvo
// ??bg?v?? - 4 - bvbg
// ??b????? - 1 - b
// ??? - 1 - r

// r ? ? ? ? v b g -- 4 -- rvbg rvbg rvbg rvb
// 0 1 2 3 0 1 2 3

// r ? ? ? v b g  -- 3
// 0 1 2 0 1 2 0

sol :: proc(input: []string) -> int {
	// for each string,
	// each chrac,
	// check the if its valgrind
	// from 1 to len(n)
	// "r?" ->  tke the subsring k - 2
	// 0 = r?  1 = ? 2 mod 2 = 0 and 3 mod 2 = 1

	min_instr := 0
	for instr in input {
		for length := 1; length <= len(instr); length += 1 {
			bins := make([dynamic][dynamic]rune, length)
			for j := 0; j < len(instr); j += 1 {
				if (instr[j] == '?') {continue}
				append(&bins[j % length], rune(instr[j]))
			}

			all_equal := true
			check_bins: for bin in bins {
				for el in bin {
					if el != bin[0] {
						all_equal = false
						break check_bins
					}
				}
			}

			if all_equal {
				min_instr += length
				break
			}
		}
	}

	return min_instr
}

parse_input :: proc(content: string) -> []string {
	res: [dynamic]string
	split_lines := strings.split_lines(content)
	for line in split_lines {
		append(&res, line)
	}

	return res[:]
}

main :: proc() {
	test_contents := util.read_file("input.txt")
	p1 := sol(parse_input(test_contents))
	p2_content := strings.concatenate(parse_input(test_contents))
	fmt.println(p2_content)
	p2 := sol(parse_input(p2_content))
	fmt.println(p2)
}
