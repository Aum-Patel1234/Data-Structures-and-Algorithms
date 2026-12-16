const std = @import("std");

const LIST_SIZE = 16;

const Replace = struct {
    n1: i64,
    n2: i64,
};
const Token_type = enum {
    num,
    mul_Num,
    div_Num,
    replace, //A->B
    oct,
    bksp,
    EOF,
};

const Token = union(Token_type) { num: i64, mul_Num: i64, div_Num: i64, replace: Replace, oct: u8, bksp: u8, EOF: void };

fn parse_int(arr: []const u8) i64 {
    return std.fmt.parseInt(i64, arr, 10) catch unreachable;
}
fn print_token_list(tokens: []const Token) void {
    for (tokens, 0..) |token, i| {
        std.debug.print("[{d}] ", .{i});

        switch (token) {
            .num => |v| std.debug.print("num: {d}\n", .{v}),
            .mul_Num => |v| std.debug.print("mul_Num: {d}\n", .{v}),
            .div_Num => |v| std.debug.print("div_Num: {d}\n", .{v}),
            .replace => |v| std.debug.print("replace: {d} -> {d}\n", .{ v.n1, v.n2 }),
            .oct => |v| std.debug.print("oct: {d}\n", .{v}),
            .bksp => |v| std.debug.print("bksp: {d}\n", .{v}),
            .EOF => {
                std.debug.print("EOF\n\n", .{});
                break;
            },
        }
    }
}

// dfs(num_token_list, ops_token_list, set, 1);
fn dfs(num_token_list: []const Token, ops_token_list: []const Token, set: *std.AutoHashMap(i64, void), ops_idx: usize, token_consumed: usize, curr_num: i64) void {
    // _ = num_token_list;
    // _ = ops_token_list;
    if (token_consumed > 3) {
        set.put(curr_num, {}) catch unreachable;
        return;
    }
    var ops_idx_local = ops_idx;
    ops_idx_local += 1;
    const len = num_token_list.len;
    while (ops_idx_local < len and ops_token_list[ops_idx_local] != .EOF) {
        var new_num = curr_num;
        switch (ops_token_list[ops_idx_local]) {
            .num => |val| {
                new_num = new_num * 10 + val;
            },
            .mul_Num => |val| {
                new_num = new_num * val;
            },
            .div_Num => |val| {
                new_num = @divFloor(new_num, val);
            },
            .replace => |v| {
                var temp: i64 = 0;
                while (new_num > 0) {
                    var d = @rem(new_num, 10);
                    if (d == v.n1)
                        d = v.n2;
                    temp = temp * 10 + d;
                    // new_num /= 10;
                    new_num = @divFloor(new_num, 10);
                }
                new_num = temp;
                // std.debug.print("prev num = {}, after replacce = {}\n", .{ curr_num, new_num });
            },
            .oct => {
                var bit: i64 = 16; // maxbits
                const temp = curr_num;
                new_num = 0;
                while (bit >= 1) {
                    bit -= 1;
                    const top = std.math.pow(i64, 8, bit); // i know i can do bit manipulation but keep simmple for nwo
                    const diff = curr_num - top;
                    if (diff < 0)
                        continue;
                    std.debug.print("\t\t\tdiff = {}, new_num = {}\n", .{ diff, new_num });
                    // new_num = (new_num * 10) + (diff / 8);
                    new_num = (new_num * 10) + @divFloor(diff, 8);
                }
                new_num += @rem(curr_num, 8);
                std.debug.print("\t\tcurr_num was {} and new_num = {}\n", .{ temp, new_num });
            },
            .bksp => {
                new_num = @divFloor(new_num, 10);
            },
            .EOF => {
                // std.debug.print("EOF\n\n", .{});
                break;
            },
        }

        ops_idx_local += 1;
        dfs(num_token_list, ops_token_list, set, ops_idx_local, token_consumed + 1, new_num);
    }
}

pub fn solve_d4_p1(arr: std.ArrayList([]const u8), allocator: std.mem.Allocator) i64 {
    // var eof_tok = Token.EOF;
    var ops_token_list: [LIST_SIZE]Token = @splat(.{ .EOF = {} });
    var num_token_list: [LIST_SIZE]Token = @splat(.{ .EOF = {} });
    var ops_tok_idx: usize = 0;
    var num_tok_idx: usize = 0;
    var set: std.AutoHashMap(i64, void) = .init(allocator);
    defer set.deinit();

    for (arr.items) |s| {
        const s_view = s[1 .. s.len - 1];

        // std.debug.print("processing: s_view ={s}\n", .{s_view});
        switch (s_view[0]) {
            '0'...'9' => { // 2 cases: num or replace
                var i: usize = 0;
                while (i < s_view.len and s_view[i] != '-') {
                    // if()
                    i += 1;
                }
                if (i >= s_view.len) { // normal num
                    const num = parse_int(s_view[0..i]);
                    num_token_list[num_tok_idx] = Token{ .num = num };
                    ops_token_list[ops_tok_idx] = Token{ .num = num };
                    num_tok_idx += 1;
                } else {
                    const n1 = parse_int(s_view[0..i]);
                    const n2 = parse_int(s_view[i + 2 .. s_view.len]);
                    ops_token_list[ops_tok_idx] = Token{ .replace = .{ .n1 = n1, .n2 = n2 } };
                    std.debug.print("replacing {} with  {}\n", .{ n1, n2 });
                }
                ops_tok_idx += 1;
            },
            '*' => {
                ops_token_list[ops_tok_idx] = Token{ .mul_Num = parse_int(s_view[1..]) };
                ops_tok_idx += 1;
            },
            '/' => {
                // std.debug.print("s = {s}\n", .{s_view});
                ops_token_list[ops_tok_idx] = Token{ .div_Num = parse_int(s_view[1..]) };
                ops_tok_idx += 1;
            },
            'a'...'z' => {
                if (s_view[0] == 'o') {
                    ops_token_list[ops_tok_idx] = Token{ .oct = 1 };
                } else {
                    ops_token_list[ops_tok_idx] = Token{ .bksp = 1 };
                }
                ops_tok_idx += 1;
            },
            else => {
                std.debug.print("\t\tThis code should be unreachable", .{});
            },
        }
    }
    print_token_list(&ops_token_list);
    print_token_list(&num_token_list);
    num_tok_idx = 0;
    while (num_token_list[num_tok_idx] != .EOF) {
        const num = num_token_list[num_tok_idx].num;
        std.debug.print("num processing: {}\n", .{num});
        dfs(&num_token_list, &ops_token_list, &set, 0, 1, num);
        num_tok_idx += 1;
    }
    // for()

    var iterator = set.iterator();
    var ans: i64 = 0;

    while (iterator.next()) |entry| {
        ans += entry.key_ptr.*;
        std.debug.print("candidate = {}\n", .{entry.key_ptr.*});
    }

    return ans;
}
