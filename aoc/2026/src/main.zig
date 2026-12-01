const std = @import("std");
const Io = std.Io;
const utils = @import("utils.zig");
const d1 = @import("d1.zig");

const _2026 = @import("_2026");

pub fn main(init: std.process.Init) !void {
    utils.println("Preparing file io for Advent of Code 2026");

    const bytes = utils.get_file_content(init) catch unreachable;
    defer init.gpa.free(bytes);

    var input_arr = utils.get_input(init.gpa, bytes, '\n');
    defer input_arr.deinit(init.gpa);

    const ans_d1 = d1.solve_d1_p1(input_arr, init.gpa) catch unreachable;
    utils.printfln("Ans for d1 = {}", .{ans_d1});

    // for (input_arr.items) |item| {
    //     std.debug.print("{s}, ", .{item});
    // }
}
