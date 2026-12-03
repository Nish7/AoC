package main

import pq "core:container/priority_queue"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

Pair :: struct {
	num:  int,
	freq: int,
}

sol :: proc(file: string, k: int, less: bool) -> int {
	// read the file
	data, err := os.read_entire_file(file, context.allocator)
	defer delete(data)
	contents := string(data)

	// implement the freq mp
	m := make(map[int]int)
	defer delete(m)

	for line in strings.split_lines_iterator(&contents) {
		num, _ := strconv.parse_int(line)
		m[num] += 1
	}

	// init the max-heap
	heap: pq.Priority_Queue(Pair)
	pq.init(&heap, proc(a, b: Pair) -> bool {
			return a.freq > b.freq
		}, pq.default_swap_proc(Pair), capacity = k)

	defer pq.destroy(&heap)


	// push the number into the heap
	for num, count in m {
		pair := Pair{num, count}

		if pq.len(heap) < k {
			pq.push(&heap, pair)
		} else if less && count < pq.peek(heap).freq {
			pq.pop(&heap)
			pq.push(&heap, pair)
		} else if !less && count > pq.peek(heap).freq {
			pq.pop(&heap)
			pq.push(&heap, pair)
		} 
	}

	// pop top-3 elements and multiply
	res: int = 1
	for i := 0; i < k; i += 1 {
		res *= pq.pop(&heap).num
	}

	return res
}

main :: proc() {
	fmt.println(sol("input.txt", 3, false))
	fmt.println(sol("input.txt", 3, true))
}
