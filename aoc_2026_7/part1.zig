const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part1: {d}\n", .{result});
}

pub fn solve(_: []const u8, _: std.mem.Allocator) !i64 {
    return error.NotImplemented;
}
