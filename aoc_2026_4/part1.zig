const std = @import("std");
const common = @import("common.zig");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part1: {d}", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !usize {
    var sum: usize = 0;
    var matrix = std.mem.splitScalar(u8, input, '\n');

    while (matrix.next()) |value| {
        const line = std.mem.trimEnd(u8, value, "\r");
        if (line.len == 0) continue;
        sum += try common.evaluate(line, allocator);
    }

    return sum;
}
