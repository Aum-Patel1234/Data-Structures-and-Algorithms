const std = @import("std");
const Io = std.Io;
const utils = @import("utils.zig");

const _2026 = @import("_2026");

pub fn main(init: std.process.Init) !void {
    utils.println("Preparing file io for Advent of Code 2026");

    const bytes = utils.get_file_content(init) catch unreachable;
    defer init.gpa.free(bytes);

    var input_arr = utils.get_input(init.gpa, bytes, '\n');
    defer input_arr.deinit(init.gpa);

    // for (input_arr.items) |item| {
    //     std.debug.print("{s}, ", .{item});
    // }
}
