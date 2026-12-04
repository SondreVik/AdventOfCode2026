const std = @import("std");

const Point = struct { column: i64, row: i64 };

const Side = struct { start: Point, end: Point };

const Vector = struct { column: i64, row: i64 };

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const part1Result = try part1(input, init.gpa);
    const part2Result = try part2(input, init.gpa);
    std.debug.print("part1: {d}\n", .{part1Result});
    std.debug.print("part2: {d}\n", .{part2Result});
}

pub fn part1(input: []const u8, allocator: std.mem.Allocator) !usize {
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

pub fn part2(input: []const u8, allocator: std.mem.Allocator) !usize {
    const matrix = try parse(input, allocator);
    defer {
        for (matrix) |row| allocator.free(row);
        allocator.free(matrix);
    }
    const count = try countAllSquares(matrix, allocator);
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
        if (!isSquare(value)) return false;
    }
    return true;
}

fn isSquare(input: u8) bool {
    return input == '#';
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

fn countAllSquares(input: [][]u8, allocator: std.mem.Allocator) !usize {
    var count: usize = 0;

    const sides = try findSides(input, allocator);
    defer allocator.free(sides);

    for (sides) |side| {
        if (!isPartOfSquare(input, side)) continue;
        count += 1;
    }

    return count;
}

fn findSides(input: [][]u8, allocator: std.mem.Allocator) ![]Side {
    var result: std.ArrayList(Side) = .empty;
    errdefer result.deinit(allocator);

    for (input, 0..) |row, row_index| {
        for (row, 0..) |value, column_index| {
            const point: Point = .{ .column = @intCast(column_index), .row = @intCast(row_index) };
            if (!isSquare(value)) continue;

            const ends = try findPoints(input, point, allocator);
            defer allocator.free(ends);

            const sides = try createSides(point, ends, allocator);
            defer allocator.free(sides);

            try result.appendSlice(allocator, sides);
        }
    }

    return result.toOwnedSlice(allocator);
}

fn findPoints(input: [][]u8, start: Point, allocator: std.mem.Allocator) ![]Point {
    var points: std.ArrayList(Point) = .empty;
    errdefer points.deinit(allocator);
    const start_col: usize = @intCast(start.column);
    const start_row: usize = @intCast(start.row);
    var row = start_row;
    while (row < input.len) : (row += 1) {
        var col = start_col + 1;
        while (col < input[row].len) : (col += 1) {
            if (!isSquare(input[row][col])) continue;
            try points.append(allocator, .{ .column = @intCast(col), .row = @intCast(row) });
        }
    }

    return points.toOwnedSlice(allocator);
}

fn createSides(start: Point, ends: []Point, allocator: std.mem.Allocator) ![]Side {
    var result: std.ArrayList(Side) = .empty;
    errdefer result.deinit(allocator);

    for (ends) |end| {
        const side: Side = .{ .start = start, .end = end };
        if (!validateSide(side)) continue;
        try result.append(allocator, side);
    }

    return result.toOwnedSlice(allocator);
}

fn isPartOfSquare(input: [][]u8, side: Side) bool {
    var vector = getVector(side);
    vector = turn90(vector);
    const pointC = walk(side.end, vector);
    if (!validatePoint(input, pointC)) return false;
    const row_c: usize = @intCast(pointC.row);
    const col_c: usize = @intCast(pointC.column);
    if (!isSquare(input[row_c][col_c])) return false;
    vector = turn90(vector);
    const pointD = walk(pointC, vector);
    if (!validatePoint(input, pointD)) return false;
    const row_d: usize = @intCast(pointD.row);
    const col_d: usize = @intCast(pointD.column);
    return validatePoint(input, pointD) and isSquare(input[row_d][col_d]);
}

fn turn90(input: Vector) Vector {
    return .{ .column = -input.row, .row = input.column };
}

fn walk(point: Point, vector: Vector) Point {
    return .{ .column = point.column + vector.column, .row = point.row + vector.row };
}

fn getVector(side: Side) Vector {
    return .{ .column = side.end.column - side.start.column, .row = side.end.row - side.start.row };
}

fn validatePoint(input: [][]u8, point: Point) bool {
    if (point.row < 0 or point.column < 0) return false;

    const row: usize = @intCast(point.row);
    const column: usize = @intCast(point.column);

    if (row >= input.len) return false;
    if (column >= input[row].len) return false;
    return true;
}

fn validateSide(side: Side) bool {
    if (side.start.row > side.end.row) return false;
    if (side.end.column - side.start.column < 0) return false;
    return true;
}
