const std = @import("std");
const part1 = @import("part1.zig");

test "day 7 part 1 example" {
    const input = @embedFile("example.txt");
    const actual = try part1.solve(input, std.testing.allocator);
    defer std.testing.allocator.free(actual);

    try std.testing.expectEqualStrings("10185,13797", actual);
}
