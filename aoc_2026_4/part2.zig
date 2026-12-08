const std = @import("std");
const common = @import("common.zig");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part2: {d}", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !usize {
    const line = try parse(input, allocator);
    defer allocator.free(line);
    return try common.evaluate(line, allocator);
}

fn parse(input: []const u8, allocator: std.mem.Allocator) ![]u8 {
    var cleaned: std.ArrayList(u8) = .empty;
    defer cleaned.deinit(allocator);

    for (input) |byte| {
        if (byte == '\n' or byte == '\r') continue;
        try cleaned.append(allocator, byte);
    }

    return cleaned.toOwnedSlice(allocator);
}
