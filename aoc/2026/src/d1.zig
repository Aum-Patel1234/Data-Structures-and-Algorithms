const std = @import("std");
const Io = std.Io;

pub fn solve_d1_p1(input: std.ArrayList([]const u8), gpa: std.mem.Allocator) !i64 {
    var map: std.AutoHashMap(i64, u64) = .init(gpa);
    defer map.deinit();

    for (input.items) |num_str| {
        const num = try std.fmt.parseInt(i64, num_str, 10);

        const curr_count = map.get(num);
        if (curr_count) |count| {
            try map.put(num, count + 1);
        } else {
            try map.put(num, 1);
        }
    }

    // i know its bad code
    var iterator = map.iterator();
    var v1: i64 = 0;
    var c1: u64 = 0;
    var v2: i64 = 0;
    var c2: u64 = 0;
    var v3: i64 = 0;
    var c3: u64 = 0;

    while (iterator.next()) |entry| {
        const key = entry.key_ptr.*;
        const value = entry.value_ptr.*;
        // std.debug.print("key: {d}, value: {d}\n", .{ key, value });
        if (value > c1) {
            v3 = v2;
            c3 = c2;
            v2 = v1;
            c2 = c1;

            v1 = key;
            c1 = value;
        } else if (value > c2) {
            v3 = v2;
            c3 = c2;

            v2 = key;
            c2 = value;
        } else if (value > c3) {
            v3 = key;
            c3 = value;
        }
    }

    return v1 * v2 * v3;
}

pub fn solve_d1_p2(input: std.ArrayList([]const u8), gpa: std.mem.Allocator) !i64 {
    var map: std.AutoHashMap(i64, u64) = .init(gpa);
    defer map.deinit();

    for (input.items) |num_str| {
        const num = try std.fmt.parseInt(i64, num_str, 10);

        const curr_count = map.get(num);
        if (curr_count) |count| {
            try map.put(num, count + 1);
        } else {
            try map.put(num, 1);
        }
    }

    // i know its bad code
    var iterator = map.iterator();
    var v1: i64 = std.math.maxInt(i64);
    var c1: u64 = std.math.maxInt(u64);
    var v2: i64 = std.math.maxInt(i64);
    var c2: u64 = std.math.maxInt(u64);
    var v3: i64 = std.math.maxInt(i64);
    var c3: u64 = std.math.maxInt(u64);

    while (iterator.next()) |entry| {
        const key = entry.key_ptr.*;
        const value = entry.value_ptr.*;
        // std.debug.print("key: {d}, value: {d}\n", .{ key, value });
        if (value < c1) {
            v3 = v2;
            c3 = c2;
            v2 = v1;
            c2 = c1;

            v1 = key;
            c1 = value;
        } else if (value < c2) {
            v3 = v2;
            c3 = c2;

            v2 = key;
            c2 = value;
        } else if (value < c3) {
            v3 = key;
            c3 = value;
        }
    }

    return v1 * v2 * v3;
}
