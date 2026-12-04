const std = @import("std");
const part1 = @import("part1.zig");
const part2 = @import("part2.zig");

test "part1: example 1" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example1.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part1: example 2" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example2.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part1: example 3" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example3.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part1: example 4" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example4.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part1: example 5" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example5.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(2, actual);
}

test "part1: example 6" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example6.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(2, actual);
}

test "part1: example 7" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example7.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(2, actual);
}

test "part1: example 8" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example8.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(2, actual);
}

test "part1: example 9" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example9.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(5, actual);
}

test "part1: example 10" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example10.txt");
    const actual = try part1.part1(input, allocator);
    try std.testing.expectEqual(30, actual);
}

test "part2: example 1" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example1.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part2: example 2" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example2.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part2: example 3" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example3.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part2: example 4" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example4.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(1, actual);
}

test "part2: example 5" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example5.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(6, actual);
}

test "part2: example 6" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example6.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(6, actual);
}

test "part2: example 7" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example7.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(5, actual);
}

test "part2: example 8" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2/example8.txt");
    const actual = try part2.part2(input, allocator);
    try std.testing.expectEqual(196, actual);
}
