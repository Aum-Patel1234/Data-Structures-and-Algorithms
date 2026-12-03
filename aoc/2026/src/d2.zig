const std = @import("std");

pub fn solve_d2_p1(str: []const u8) u64 {
    const main_str = "roygbv";
    var ans: u64 = 0;
    var curr_pos: usize = 0;

    for (str) |ch| {
        // std.debug.print("at char = {}\n", .{ch});
        if (ch == main_str.*[curr_pos]) {
            ans += 6;
        } else {
            while (ch != main_str.*[curr_pos] and ch != '\n') {
                curr_pos = (curr_pos + 1) % main_str.len;
                ans += 1;
            }
        }
    }

    return ans;
}

// part 2

/// we can memoize but feeling lazy
fn get_dist(c1: u8, c2: u8) u64 {
    const main_str = "roygbvroygbv";

    var i: usize = 0;
    while (main_str[i] != c1)
        i += 1;
    i += 1;

    var dist: u64 = 1;
    while (main_str[i] != c2) {
        dist += 1;
        i += 1;
        // i = (i + 1) % main_str.len;
    }

    return dist;
}
