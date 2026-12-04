const std = @import("std");
const common = @import("common.zig");
const Point = common.Point;
const parse = common.parse;
const isSquare = common.isSquare;

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const part1Result = try solve(input, init.gpa);
    std.debug.print("part1: {d}\n", .{part1Result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !usize {
    const matrix = try parse(input, allocator);
    defer {
        for (matrix) |row| allocator.free(row);
        allocator.free(matrix);
    }
    var count: usize = 0;

    for (matrix, 0..) |row, row_index| {
        for (row, 0..) |_, column_index| {
            const point: Point = .{ .row = @intCast(row_index), .column = @intCast(column_index) };
            count += try countSquares(matrix, point);
        }
    }

    return count;
}

fn allSquare(input: [4]u8) bool {
    for (input) |value| {
        if (!isSquare(value)) return false;
    }
    return true;
}

fn countSquares(input: [][]u8, start: Point) !usize {
    const start_row: usize = @intCast(start.row);
    const start_col: usize = @intCast(start.column);
    if (input[start_row][start_col] != '#') return 0;
    var squares: usize = 0;

    const top = input[start_row];
    const left = start_col;
    var bottom = start_row + 1;
    var right = start_col + 1;

    while (bottom < input.len and right < top.len) : ({
        bottom += 1;
        right += 1;
    }) {
        if (input[bottom][right] != '#') continue;

        const corners = [4]u8{ top[left], top[right], input[bottom][left], input[bottom][right] };
        if (!allSquare(corners)) continue;
        squares += 1;
    }

    return squares;
}
