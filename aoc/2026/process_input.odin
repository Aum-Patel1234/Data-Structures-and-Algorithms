package main

import "core:fmt"
import "core:os"

get_data_from_file :: #force_inline proc(file_path: string) -> (string, bool) {
	data, err := os.read_entire_file(file_path, context.allocator)
	if err != nil {
		fmt.println("Error reading input file: ", err)
		return "", false
	}

	return string(data), true
}

get_arr_input :: #force_inline proc(data: ^string, seperator: rune) -> ([dynamic]string, bool) {
	input_arr, err := make([dynamic]string)
	if err != nil {
		fmt.println("erro in get_arr_input func: ", err)
		return nil, false
	}

	prev_i := 0
	for char, idx in data^ {
		// fmt.println(typeid_of(type_of(idx)), typeid_of(type_of(char)))
		if char == seperator {
			append(&input_arr, data[prev_i:idx])
			prev_i = idx + 1
		}
	}

	return input_arr, true
}
