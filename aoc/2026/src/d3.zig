const std = @import("std");

const Point = struct { width: usize, height: usize };

// remeber to free memory
fn get_all_pts(allocator: std.mem.Allocator, str: []const u8, m: usize, n: usize) std.ArrayList(Point) {
    var arr: std.ArrayList(Point) = .empty;
    for (0..m) |i| {
        for (0..n) |j| {
            if (str[i * (n + 1) + j] == '#')
                arr.append(allocator, .{ .width = i, .height = j }) catch unreachable;
        }
    }

    return arr;
}
fn get_grid_width_height(str: []const u8) Point {
    var idx: usize = 0;
    while (str[idx] != '\n') : (idx += 1) {}
    const m = idx;

    idx = 0;
    var n: usize = 0;
    while (idx < str.len) : (idx += (m + 1)) {
        n += 1;
    }

    return .{ .width = m, .height = n };
}

pub fn solve_d3_p1(allocator: std.mem.Allocator, str: []const u8) u64 {
    const w_h = get_grid_width_height(str);
    std.debug.print("size: m = {}, n = {}\n", .{ w_h.width, w_h.height });
    var arr = get_all_pts(allocator, str, w_h.height, w_h.width);
    defer arr.deinit(allocator);

    // for (1..20) |i| {
    //     std.debug.print("pt: m = {}, n = {}\n", .{ arr.items[arr.items.len - i].x, arr.items[arr.items.len - i].y });
    // }
    const items = arr.items;
    var set = std.AutoHashMap(Point, void).init(allocator);
    defer set.deinit();

    for (items) |p| {
        set.put(p, {}) catch unreachable;
    }

    var ans: u64 = 0;
    for (0..items.len - 1) |i| {
        for (i + 1..items.len) |j| {
            const curr_row = items[i].width;
            const next_row = items[j].width;
            if (curr_row != next_row)
                break;

            const p1 = items[i];
            const p2 = items[j];
            const dist = p2.height - p1.height;

            const bottom_right: Point = .{ .width = curr_row + dist, .height = p2.height };
            // std.debug.print("btr: x = {}, y = {}\n", bottom_right);
            if (!set.contains(bottom_right))
                continue;
            const bottom_left: Point = .{ .width = curr_row + dist, .height = p1.height };
            // std.debug.print("btl: x = {}, y = {}\n", bottom_right);
            if (!set.contains(bottom_left))
                continue;

            ans += 1;
        }
        // break;
    }

    return ans;
}

pub fn solve_d3_p2(allocator: std.mem.Allocator, str: []const u8) u64 {
    const w_h = get_grid_width_height(str);
    std.debug.print("size: m = {}, n = {}\n", .{ w_h.width, w_h.height });
    var arr = get_all_pts(allocator, str, w_h.height, w_h.width);
    defer arr.deinit(allocator);

    // for (1..20) |i| {
    //     std.debug.print("pt: m = {}, n = {}\n", .{ arr.items[arr.items.len - i].x, arr.items[arr.items.len - i].y });
    // }
    const items = arr.items;
    var set = std.AutoHashMap(Point, void).init(allocator);
    defer set.deinit();

    for (items) |p| {
        set.put(p, {}) catch unreachable;
    }

    var ans: u64 = 0;
    for (0..items.len - 1) |i| {
        for (i + 1..items.len) |j| {
            // if (curr_row != next_row)
            //     break;

            const p1 = items[i];
            const p2 = items[j];
            const dx = p2.width - p1.width;
            const dy = p2.height - p1.height;

            const bottom_right: Point = .{ .width = p1.width - dy, .height = p1.height + dx };
            const bottom_left: Point = .{ .width = p2.width - dy, .height = p2.height + dx };
            if (set.contains(bottom_right) and set.contains(bottom_left)) {
                ans += 1;
            }

            const top_right: Point = .{ .width = p1.width + dy, .height = p1.height - dx };
            const top_left: Point = .{ .width = p2.width + dy, .height = p2.height - dx };
            if (set.contains(top_right) and set.contains(top_left)) {
                ans += 1;
            }
        }
        // break;
    }

    return ans / 4;
}
