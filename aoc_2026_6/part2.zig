const std = @import("std");
const common = @import("common.zig");

pub const CellPosition = struct { value: usize, x: i64, y: i64 };

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const knownCoordinates = [_]CellPosition{
        .{ .x = 47, .y = 30, .value = 1 },
        .{ .x = 29, .y = 59, .value = 2 },
        .{ .x = 56, .y = 35, .value = 3 },
    };
    const result = try solve(input, &knownCoordinates, 2026, init.gpa);
    defer init.gpa.free(result);
    std.debug.print("part2: {s}\n", .{result});
}

pub fn solve(input: []const u8, knownCoordinates: []const CellPosition, target: usize, allocator: std.mem.Allocator) ![]u8 {
    const relations = try common.parse(input, allocator);
    defer allocator.free(relations);

    _ = knownCoordinates;
    _ = target;

    return error.NotImplemented;
}

fn print(position: CellPosition, allocator: std.mem.Allocator) ![]u8 {
    return std.fmt.allocPrint(allocator, "{d},{d}", .{ position.x, position.y });
}
