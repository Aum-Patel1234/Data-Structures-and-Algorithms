const std = @import("std");

pub inline fn println(str: []const u8) void {
    std.debug.print("{s}\n", .{str});
}

pub inline fn printfln(comptime str: []const u8, args: anytype) void {
    std.debug.print(str ++ "\n", args);
}

// get heap allocated file bytes
pub fn get_file_content(init: std.process.Init) ![]const u8 {
    var args = init.minimal.args.iterate();
    // _ = args.skip(); // skip first arg
    const first_arg = args.next() orelse return error.MissingInputFile;
    _ = first_arg;
    const file_name = args.next() orelse return error.MissingInputFile;
    // printfln("first_arg = {s},  {s}", .{ first_arg, file_name });

    const content = std.Io.Dir.cwd().readFileAlloc(init.io, file_name, init.gpa, .unlimited) catch unreachable;
    return content;
}

// given input bytes give out arr seperated by seperator
pub fn get_input(gpa: std.mem.Allocator, bytes: []const u8, seperator: u8) std.ArrayList([]const u8) {
    var list: std.ArrayList([]const u8) = .empty;

    var prev_idx: usize = 0;
    for (0.., bytes) |i, byte| {
        if (byte == seperator) {
            list.append(gpa, bytes[prev_idx..i]) catch unreachable;
            prev_idx = i + 1;
        }
    }
    list.append(gpa, bytes[prev_idx .. bytes.len - 1]) catch unreachable;

    return list;
}
