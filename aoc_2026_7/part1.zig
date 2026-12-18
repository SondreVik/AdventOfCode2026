const std = @import("std");
const common = @import("common.zig");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    defer init.gpa.free(result);
    std.debug.print("part1: {s}\n", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) ![]u8 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    var memory = std.StringHashMap([]const u8).init(allocator);
    defer memory.deinit();

    while (lines.next()) |line| {
        var parts = std.mem.splitSequence(u8, line, " is ");
        const point = parts.next() orelse return error.NoPoint;
        const instruction = parts.next() orelse return error.NoInstruction;
        try memory.put(point, instruction);
    }

    const position = try common.find("SHOVEL", &memory, allocator);

    return common.print(position, allocator);
}
