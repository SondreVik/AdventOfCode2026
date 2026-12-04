const std = @import("std");

const Point = struct { column: usize, row: usize };

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const part1Result = try part1(input, init.gpa);
    std.debug.print("part1: {d}\n", .{part1Result});
}

pub fn part1(input: []const u8, allocator: std.mem.Allocator) !usize {
    const matrix = try parse(input, allocator);
    defer {
        for (matrix) |row| allocator.free(row);
        allocator.free(matrix);
    }
    var count: usize = 0;
    var point: Point = .{ .column = 0, .row = 0 };

    while (point.row < matrix.len) : (point.row += 1) {
        point.column = 0;
        while (point.column < matrix[point.row].len) : (point.column += 1) {
            count += try countSquares(matrix, point);
        }
    }

    return count;
}

fn parse(input: []const u8, allocator: std.mem.Allocator) ![][]u8 {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var result: std.ArrayList([]u8) = .empty;
    errdefer {
        for (result.items) |bytes| allocator.free(bytes);
        result.deinit(allocator);
    }

    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, "\t\r");
        var row: std.ArrayList(u8) = .empty;
        for (trimmed) |symbol| {
            try row.append(allocator, symbol);
        }
        const bytes = try row.toOwnedSlice(allocator);
        errdefer allocator.free(bytes);
        try result.append(allocator, bytes);
    }
    return try result.toOwnedSlice(allocator);
}

fn allSquare(input: [4]u8) bool {
    for (input) |value| {
        if (value != '#') return false;
    }
    return true;
}

fn countSquares(input: [][]u8, start: Point) !usize {
    if (input[start.row][start.column] != '#') return 0;
    var squares: usize = 0;

    const top = input[start.row];
    const left = start.column;
    var bottom = start.row + 1;
    var right = start.column + 1;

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
