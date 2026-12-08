const std = @import("std");
const common = @import("common.zig");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part1: {d}", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !i64 {
    const commands = try common.parse(input, allocator);
    defer allocator.free(commands);
    return try common.calculate(commands, 3, allocator);
}
