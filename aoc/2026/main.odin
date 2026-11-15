package main

import "core:fmt"

main :: proc() {
	fmt.println("Making preparations for parsing input in Advent of Code.")

	data, ok := get_data_from_file("input.txt")
	if !ok do return
	defer delete(data)

	arr: [dynamic]string
	arr, ok = get_arr_input(&data, '\n')
	if !ok do return
	defer delete(arr)

	fmt.println(arr)
}
