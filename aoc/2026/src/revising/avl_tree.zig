const std = @import("std");

const tree_node = struct { left: ?*tree_node, right: ?*tree_node, val: f32 };
const AVL = struct {
    root: ?*tree_node,

    fn get_height(node: ?*const tree_node) i32 {
        const n = node orelse return 0;
        const left = get_height(n.left);
        const right = get_height(n.right);
        return @max(left, right) + 1;
    }
    // const lr = struct { left: i32, right: i32 };
    // inline fn get_left_right_height(node: ?*const tree_node) lr {
    //     const n = node orelse return .{ .left = 0, .right = 0 };
    //     const left = get_height(n.left);
    //     const right = get_height(n.right);
    //     return .{ .left = left, .right = right };
    // }
    inline fn left_rotate(child: *tree_node, parent: *tree_node) *tree_node {
        parent.right = child.left;
        child.left = parent;
        return child;
    }
    inline fn right_rotate(child: *tree_node, parent: *tree_node) *tree_node {
        parent.left = child.right;
        child.right = parent;
        return child;
    }
    inline fn left_right_rotate(child: *tree_node, parent: *tree_node, child_right: *tree_node) *tree_node {
        child.right = child_right.left;
        child_right.left = child;
        parent.left = child_right.right;
        child_right.right = parent;
        return child_right;
    }
    inline fn right_left_rotate(child: *tree_node, parent: *tree_node, child_left: *tree_node) *tree_node {
        // const child_left = child.left orelse unreachable;
        child.left = child_left.right;
        child_left.right = child;
        parent.right = child_left.left;
        child_left.left = parent;
        return child_left;
    }

    inline fn create_node(allocator: std.mem.Allocator, val: f32) !*tree_node {
        var new_node = try allocator.create(tree_node);
        new_node.val = val;
        new_node.left = null;
        new_node.right = null;
        return new_node;
    }
    fn _balance(node: *tree_node) *tree_node {
        const left = get_height(node.left);
        const right = get_height(node.right);
        if (left > right) {
            if (left - right > 1) {
                const l = node.left orelse unreachable;
                if (l.right) |rc| {
                    if (l.left) |lc| {
                        const llh = get_height(lc);
                        const lrh = get_height(rc);
                        if (llh > lrh) {
                            return right_rotate(l, node);
                        } else {
                            return left_right_rotate(l, node, rc);
                        }
                    } else {
                        return left_right_rotate(l, node, rc);
                    }
                } else {
                    return right_rotate(l, node);
                }
            }
        } else {
            if (right - left > 1) {
                const r = node.right orelse unreachable;
                if (r.left) |lc| {
                    if (r.right) |rc| {
                        const rlh = get_height(lc);
                        const rrh = get_height(rc);
                        if (rlh > rrh) {
                            return right_left_rotate(r, node, lc);
                        } else {
                            return left_rotate(r, node);
                        }
                    } else {
                        return right_left_rotate(r, node, lc);
                    }
                } else {
                    return left_rotate(r, node);
                }
            }
        }
        return node;
    }
    fn insert_raw_node(allocator: std.mem.Allocator, node: ?*tree_node, val: f32) !?*tree_node {
        const n = node orelse return try create_node(allocator, val);
        if (val == n.val) {
            return n;
        }
        if (n.val > val) {
            n.left = try insert_raw_node(allocator, n.left, val);
            return _balance(n);
        } else {
            n.right = try insert_raw_node(allocator, n.right, val);
            return _balance(n);
        }
    }

    const pc = struct { child: *tree_node, parent: *tree_node };
    /// only when its unbalalnced
    // fn _get_parent_child(node: *tree_node) pc {
    //     const l = get_height(node.left);
    //     const r = get_height(node.right);
    // }
    fn _insert(self: *AVL, allocator: std.mem.Allocator, val: f32) !*tree_node {
        const root = self.root orelse {
            return try create_node(allocator, val);
        };

        return try insert_raw_node(allocator, root, val) orelse error.InvalidTreeState;
    }
    pub fn insert(self: *AVL, allocator: std.mem.Allocator, val: f32) !void {
        self.root = try self._insert(allocator, val);
    }
    // pub fn get_node_parent(node: ?*const tree_node, parent: ?*const tree_node, val: f32) ?struct { parent: ?*const tree_node, node: *const tree_node } {
    //     const n = node orelse return null;
    //     if (n.val == val) {
    //         return .{ .node = n, .parent = parent };
    //     } else if (n.val > val)
    //         return get_node_parent(n.left, n, val);
    //     return get_node_parent(n.right, n, val);
    // }
    // pub fn delete(self: *AVL, val: f32) bool {
    //     const n = self.root orelse return false;
    //     const node_parent = get_node_parent(n, null, val) orelse return false;
    //     _ = node_parent;
    //     return true;
    // }
    fn _search(node: ?*const tree_node, val: f32) bool {
        const n = node orelse return false;
        if (n.val == val)
            return true;
        return if (n.val > val) _search(n.left, val) else _search(n.right, val);
    }

    pub fn search(self: *const AVL, val: f32) bool {
        const n = self.root orelse return false;
        return _search(n, val);
    }
    fn _destroy(
        root: ?*tree_node,
        allocator: std.mem.Allocator,
    ) void {
        const node = root orelse return;
        _destroy(node.left, allocator);
        _destroy(node.right, allocator);
        allocator.destroy(node);
    }

    pub fn destroy(self: *AVL, allocator: std.mem.Allocator) !void {
        const root = self.root orelse return;
        _destroy(root, allocator);
    }
};

const testing = std.testing;

// ==========================================
// INSERTION TESTS
// ==========================================

test "empty tree" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try testing.expect(tree.root == null);
    try testing.expect(!tree.search(10));

    try tree.destroy(allocator);
}

test "insert one node" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 10);

    try testing.expect(tree.search(10));
    try testing.expect(!tree.search(20));

    try tree.destroy(allocator);
}

test "insert multiple nodes" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 10);
    try tree.insert(allocator, 20);
    try tree.insert(allocator, 30);
    try tree.insert(allocator, 40);
    try tree.insert(allocator, 50);

    try testing.expect(tree.search(10));
    try testing.expect(tree.search(20));
    try testing.expect(tree.search(30));
    try testing.expect(tree.search(40));
    try testing.expect(tree.search(50));
    try testing.expect(!tree.search(60));

    try tree.destroy(allocator);
}

test "insert ascending values" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    for (0..100) |i| {
        try tree.insert(allocator, @floatFromInt(i));
    }

    for (0..100) |i| {
        try testing.expect(tree.search(@floatFromInt(i)));
    }

    try tree.destroy(allocator);
}

test "insert descending values" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    var i: usize = 100;

    while (i > 0) {
        i -= 1;
        try tree.insert(allocator, @floatFromInt(i));
    }

    for (0..100) |j| {
        try testing.expect(tree.search(@floatFromInt(j)));
    }

    try tree.destroy(allocator);
}

test "duplicate insertion" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 10);
    try tree.insert(allocator, 10);
    try tree.insert(allocator, 10);

    try testing.expect(tree.search(10));

    try tree.destroy(allocator);
}

test "insert negative values" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, -10);
    try tree.insert(allocator, -20);
    try tree.insert(allocator, -5);
    try tree.insert(allocator, 0);

    try testing.expect(tree.search(-10));
    try testing.expect(tree.search(-20));
    try testing.expect(tree.search(-5));
    try testing.expect(tree.search(0));

    try tree.destroy(allocator);
}

test "insert floating point values" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 1.5);
    try tree.insert(allocator, 2.75);
    try tree.insert(allocator, 0.25);
    try tree.insert(allocator, -3.5);

    try testing.expect(tree.search(1.5));
    try testing.expect(tree.search(2.75));
    try testing.expect(tree.search(0.25));
    try testing.expect(tree.search(-3.5));

    try tree.destroy(allocator);
}

test "large number of nodes" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    for (0..1000) |i| {
        try tree.insert(allocator, @floatFromInt(i));
    }

    for (0..1000) |i| {
        try testing.expect(tree.search(@floatFromInt(i)));
    }

    try testing.expect(!tree.search(1001));

    try tree.destroy(allocator);
}

// ==========================================
// SEARCH TESTS
// ==========================================

test "search existing and missing values" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 50);
    try tree.insert(allocator, 30);
    try tree.insert(allocator, 70);
    try tree.insert(allocator, 20);
    try tree.insert(allocator, 40);

    try testing.expect(tree.search(50));
    try testing.expect(tree.search(30));
    try testing.expect(tree.search(70));
    try testing.expect(tree.search(20));
    try testing.expect(tree.search(40));

    try testing.expect(!tree.search(10));
    try testing.expect(!tree.search(60));
    try testing.expect(!tree.search(80));

    try tree.destroy(allocator);
}

test "search in empty tree" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try testing.expect(!tree.search(10));
    try testing.expect(!tree.search(0));
    try testing.expect(!tree.search(-10));

    try tree.destroy(allocator);
}

// ==========================================
// AVL ROTATION TESTS
// ==========================================

test "LL rotation" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 30);
    try tree.insert(allocator, 20);
    try tree.insert(allocator, 10);

    try testing.expect(tree.search(10));
    try testing.expect(tree.search(20));
    try testing.expect(tree.search(30));

    try testing.expectEqual(@as(f32, 20), tree.root.?.val);

    try tree.destroy(allocator);
}

test "RR rotation" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 10);
    try tree.insert(allocator, 20);
    try tree.insert(allocator, 30);

    try testing.expect(tree.search(10));
    try testing.expect(tree.search(20));
    try testing.expect(tree.search(30));

    try testing.expectEqual(@as(f32, 20), tree.root.?.val);

    try tree.destroy(allocator);
}

test "LR rotation" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 30);
    try tree.insert(allocator, 10);
    try tree.insert(allocator, 20);

    try testing.expect(tree.search(10));
    try testing.expect(tree.search(20));
    try testing.expect(tree.search(30));

    try testing.expectEqual(@as(f32, 20), tree.root.?.val);

    try tree.destroy(allocator);
}

test "RL rotation" {
    var tree = AVL{ .root = null };
    const allocator = testing.allocator;

    try tree.insert(allocator, 10);
    try tree.insert(allocator, 30);
    try tree.insert(allocator, 20);

    try testing.expect(tree.search(10));
    try testing.expect(tree.search(20));
    try testing.expect(tree.search(30));

    try testing.expectEqual(@as(f32, 20), tree.root.?.val);

    try tree.destroy(allocator);
}

// ==========================================
// DELETION TESTS (ENABLE LATER)
// ==========================================

// test "delete root node" {
//     var tree = AVL{ .root = null };
//     const allocator = testing.allocator;
//
//     try tree.insert(allocator, 10);
//     try testing.expect(tree.delete(10));
//     try testing.expect(!tree.search(10));
//     try testing.expect(tree.root == null);
//
//     try tree.destroy(allocator);
// }

// test "delete leaf node" {
//     var tree = AVL{ .root = null };
//     const allocator = testing.allocator;
//
//     try tree.insert(allocator, 20);
//     try tree.insert(allocator, 10);
//     try tree.insert(allocator, 30);
//
//     try testing.expect(tree.delete(10));
//     try testing.expect(!tree.search(10));
//     try testing.expect(tree.search(20));
//     try testing.expect(tree.search(30));
//
//     try tree.destroy(allocator);
// }
