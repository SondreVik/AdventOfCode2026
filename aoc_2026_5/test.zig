const std = @import("std");
const part1 = @import("part1.zig");
const part2 = @import("part2.zig");

test "part1: example 1" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example.txt");
    const actual = try part1.solve(input, allocator);
    try std.testing.expectEqual(4268, actual);
}

test "part2: example 1" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example.txt");
    const actual = try part2.solve(input, allocator);
    try std.testing.expectEqual(35332647, actual);
}
