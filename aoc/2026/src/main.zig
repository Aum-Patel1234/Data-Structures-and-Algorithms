const std = @import("std");
const Io = std.Io;
const utils = @import("utils.zig");
const d1 = @import("d1.zig");
const d2 = @import("d2.zig");

const _2026 = @import("_2026");

pub fn main(init: std.process.Init) !void {
    utils.println("Preparing file io for Advent of Code 2026");

    const bytes = utils.get_file_content(init) catch unreachable;
    defer init.gpa.free(bytes);

    // D1
    // var input_arr = utils.get_input(init.gpa, bytes, '\n');
    // defer input_arr.deinit(init.gpa);
    //
    // const ans_d1 = d1.solve_d1_p1(input_arr, init.gpa) catch unreachable;
    // const ans_d2 = d1.solve_d1_p2(input_arr, init.gpa) catch unreachable;
    // utils.printfln("Ans for d1 part 1 = {}\nAns for part 2 = {}", .{ ans_d1, ans_d2 });

    // D2
    // std.debug.print("{s}", .{bytes});

    utils.printfln("ans to d2 p1 = {}", .{d2.solve_d2_p1(bytes)});
    // utils.printfln("ans to d2 p2 = {}", .{d2.solve_d2_p2(bytes)});

    // for (input_arr.items) |item| {
    //     std.debug.print("{s}, ", .{item});
    // }
}
