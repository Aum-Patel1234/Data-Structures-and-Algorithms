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
fn dfs(num_token_list: []const Token, ops_token_list: []const Token, set: *std.AutoHashMap(i64, void), token_consumed: usize, curr_num: i64) void {
    if (num_digits(curr_num) > 4 or set.contains(curr_num)) {
        return;
    }
    set.put(curr_num, {}) catch unreachable;
    // const len = num_token_list.len;
    for (ops_token_list) |op| {
        if (op == .EOF) break;

        var new_num = curr_num;
        switch (op) {
            .num => |val| {
                var digits: i64 = 1;
                var temp = val;
                while (temp >= 10) {
                    digits += 1;
                    temp = @divFloor(temp, 10);
                }
                new_num = new_num * std.math.pow(i64, 10, digits) + val;
            },
            .mul_Num => |val| {
                new_num = new_num * val;
            },
            .div_Num => |val| {
                new_num = @divFloor(new_num, val);
            },
            .replace => |v| {
                if (new_num == 0 and v.n1 == 0) {
                    new_num = v.n2;
                } else {
                    var temp: i64 = 0;
                    var pow: i64 = 0;
                    while (new_num > 0) {
                        var d = @rem(new_num, 10);
                        if (d == v.n1)
                            d = v.n2;
                        temp = std.math.pow(i64, 10, pow) * d + temp;
                        pow += 1;
                        // new_num /= 10;
                        new_num = @divFloor(new_num, 10);
                    }
                    new_num = temp;
                }
                std.debug.print("prev num = {}, after replacce = {} (v.n1 = {}, v.n2 = {})\n", .{ curr_num, new_num, v.n1, v.n2 });
            },
            .oct => {
                var bit: i64 = 16; // maxbits
                var temp = new_num;
                new_num = 0;

                while (bit >= 1) {
                    bit -= 1;
                    const top = std.math.pow(i64, 8, bit); // i know i can do bit manipulation but keep simmple for nwo
                    // belwo commented is just stupidty idont know what i was thinkign
                    // const diff = temp - top;
                    // std.debug.print("diff= {}\n", .{diff});
                    // if (diff < 0)
                    //     continue;
                    // new_num = (new_num * 10) + (diff / 8);
                    const multiplier = @divFloor(temp, top);
                    new_num = (new_num * 10) + multiplier;
                    temp -= top * multiplier;
                    // std.debug.print("\t\t\tdiff = {}, new_num = {}, temp = {}, top = {}, bit= {}\n", .{ diff, new_num, temp, top, bit });
                }

                std.debug.print("\t\tcurr_num was {} and new_num = {}\n", .{ curr_num, new_num });
            },
            .bksp => {
                new_num = @divFloor(new_num, 10);
            },
            .EOF => {
                // std.debug.print("EOF\n\n", .{});
                break;
            },
        }

        // if (num_digits(new_num) > 4) {
        //     dfs(num_token_list, ops_token_list, set, token_consumed + 1, curr_num);
        // } else {
        dfs(num_token_list, ops_token_list, set, token_consumed + 1, new_num);
        // }
    }
}
pub fn num_digits(num: i64) i64 {
    var temp = num;
    var digits: i64 = 0;
    while (temp > 0) : (temp = @divFloor(temp, 10))
        digits += 1;
    return digits;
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

        std.debug.print("processing: s_view ={s}\n", .{s_view});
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
    dfs(&num_token_list, &ops_token_list, &set, 0, 0);
    // for()

    var iterator = set.iterator();
    var ans: i64 = 0;

    while (iterator.next()) |entry| {
        ans += entry.key_ptr.*;
        std.debug.print("candidate = {}\n", .{entry.key_ptr.*});
    }

    return ans;
}
