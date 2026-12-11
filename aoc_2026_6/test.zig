const std = @import("std");
const part1 = @import("part1.zig");
const part2 = @import("part2.zig");

test "part1: example 1" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example.txt");
    const actual = try part1.solve(input, allocator);
    try std.testing.expectEqual(6, actual);
}

test "part2: example places light 7 at 12,22" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example.txt");
    const knownCoordinates = [_]part2.CellPosition{
        .{ .value = 1, .x = 11, .y = 20 },
        .{ .value = 2, .x = 10, .y = 22 },
        .{ .value = 3, .x = 12, .y = 20 },
    };

    const actual = try part2.solve(input, &knownCoordinates, 7, allocator);
    defer allocator.free(actual);
    try std.testing.expectEqualStrings("12,22", actual);
}
