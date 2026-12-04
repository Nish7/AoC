package util

import "core:os"
import "core:strings"

read_file :: proc(file: string) -> string {
	data, err := os.read_entire_file(file, context.allocator)
	contents := string(data)
	return contents
}

parse_grid :: proc(input: string) -> [dynamic][dynamic]rune {
    rows := make([dynamic][dynamic]rune, 0)
    text := input

    for line in strings.split_lines_iterator(&text)  {
        row := make([dynamic]rune, 0)
        for ch in line { append(&row, ch)}
        append(&rows, row)
    }

    return rows
}
