const std = @import("std");
const Io = std.Io;
const utils = @import("utils.zig");
const d1 = @import("d1.zig");
const d2 = @import("d2.zig");
const d3 = @import("d3.zig");
const d5 = @import("d5.zig");

const _2026 = @import("_2026");

pub fn main(init: std.process.Init) !void {
    utils.println("Preparing file io for Advent of Code 2026");

    const bytes = utils.get_file_content(init) catch unreachable;
    defer init.gpa.free(bytes);

    // D1
    var input_arr = utils.get_input(init.gpa, bytes, ' ');
    defer input_arr.deinit(init.gpa);
    //
    // const ans_d1 = d1.solve_d1_p1(input_arr, init.gpa) catch unreachable;
    // const ans_d2 = d1.solve_d1_p2(input_arr, init.gpa) catch unreachable;
    // utils.printfln("Ans for d1 part 1 = {}\nAns for part 2 = {}", .{ ans_d1, ans_d2 });

    // D2
    // std.debug.print("{s}", .{bytes});
    // utils.printfln("ans to d2 p1 = {}", .{d2.solve_d2_p1(bytes)});
    // utils.printfln("ans to d2 p2 = {}", .{d2.solve_d2_p2(bytes)});

    // D3
    // utils.printfln("ans to d3 p1 = {}", .{d3.solve_d3_p1(init.gpa, "#..\n.#.\n")});
    // const str1 =
    //     \\#..#
    //     \\.##.
    //     \\.##.
    //     \\#..#
    // ;
    //
    // const str2 =
    //     \\#.#.#
    //     \\.....
    //     \\#.#.#
    //     \\.....
    //     \\#.#.#
    // ;
    //
    // utils.printfln("ans to d3 p1 = {}", .{d3.solve_d3_p1(init.gpa, str1)});
    // utils.printfln("ans to d3 p1 = {}", .{d3.solve_d3_p1(init.gpa, str2)});

    // utils.printfln("ans to d3 p1 = {}", .{d3.solve_d3_p1(init.gpa, bytes)});
    // utils.printfln("ans to d3 p2 = {}", .{d3.solve_d3_p2(init.gpa, bytes)});

    // D5
    utils.printfln("ans to d5 p1 = {}", .{d5.solve_d4_p1(input_arr, init.gpa)});
    // utils.printfln("ans to d5 p1 = {}", .{d5.num_digits(320)});
    // utils.printfln("ans to d5 p1 = {}", .{d5.num_digits(3)});
    // utils.printfln("ans to d5 p1 = {}", .{d5.num_digits(32)});
    // utils.printfln("ans to d5 p1 = {}", .{d5.num_digits(3220)});
    // utils.printfln("ans to d5 p1 = {}", .{d5.num_digits(32022)});

    // var arr: std.ArrayList([]const u8) = .empty;
    //
    // try arr.append(init.gpa, "[32]");
    // try arr.append(init.gpa, "[oct]");
    // defer arr.deinit(init.gpa);
    //
    // utils.printfln("ans to d5 p1 = {}", .{
    //     d5.solve_d4_p1(arr, init.gpa),
    // });

    // for (input_arr.items) |item| {
    //     std.debug.print("{s}, ", .{item});
    // }
}
