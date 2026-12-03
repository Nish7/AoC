package util

import "core:os"

read_file :: proc(file: string) -> string {
	data, err := os.read_entire_file(file, context.allocator)
	contents := string(data)
	return contents
}
