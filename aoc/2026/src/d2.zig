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
    if (c1 == c2)
        return 6;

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
pub fn solve_d2_p2(str: []const u8) u64 {
    const main_str = "rvbgyo";

    var buffer: [1024]u8 = @splat(0);
    var idx: usize = 0;
    // grp isntrctions
    for (main_str) |main_ch| {
        for (str) |ch| {
            if (main_ch == ch) {
                buffer[idx] = ch;
                idx += 1;
            }
        }
    }
    // std.debug.print("{} {s}\n", .{ str.len, temp });

    const temp = buffer[0..idx];
    idx = 0;
    var ans: u64 = 0;
    var vis: [1024]bool = @splat(false);
    var current: u8 = 'r';

    for (0..temp.len) |_| {
        // if (current == '\n')
        //     break;

        // const curr = temp[i];
        var max_dist: u64 = 0;
        var curr_dist: u64 = 0;
        var chosen_idx: usize = 0;

        for (0..temp.len) |j| {
            if (vis[j])
                continue;

            curr_dist = get_dist(current, temp[j]);
            if (curr_dist > max_dist) {
                chosen_idx = j;
                max_dist = curr_dist;
            }
        }

        ans += max_dist;
        current = temp[chosen_idx];
        vis[chosen_idx] = true;
    }

    return ans;
}
