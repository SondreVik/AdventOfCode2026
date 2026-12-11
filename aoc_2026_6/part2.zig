const std = @import("std");
const common = @import("common.zig");

pub const CellPosition = struct { value: usize, x: i64, y: i64 };
const Poisition = struct { x: i64, y: i64 };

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
    const relations = try common.parse(input, allocator, true);
    defer allocator.free(relations);
    const answer = try search(relations, knownCoordinates, target, allocator);

    return try print(answer, allocator);
}

fn print(position: CellPosition, allocator: std.mem.Allocator) ![]u8 {
    return std.fmt.allocPrint(allocator, "{d},{d}", .{ position.x, position.y });
}

fn search(relations: []const common.Relation, knownCoordinates: []const CellPosition, target: usize, allocator: std.mem.Allocator) !CellPosition {
    if (relations.len == 0) return error.TargetNotFound;
    for (knownCoordinates) |position| {
        if (position.value == target) return position;
    }
    const more = try findMore(relations, knownCoordinates, allocator);
    defer allocator.free(more);
    return search(relations, more, target, allocator);
}

fn findMore(relations: []const common.Relation, knownCoordinates: []const CellPosition, allocator: std.mem.Allocator) ![]CellPosition {
    var candidates: std.ArrayList(CellPosition) = .empty;
    defer candidates.deinit(allocator);

    for (knownCoordinates) |known| {
        try candidates.append(allocator, known);
    }

    var positions: std.ArrayList(CellPosition) = .empty;
    defer positions.deinit(allocator);

    while (candidates.pop()) |candidate| {
        if (candidates.items.len <= 1) continue;
        for (candidates.items) |secondCandidate| {
            const newPositions = try findCommonPositions(relations, candidate, secondCandidate, allocator);
            defer allocator.free(newPositions);
            try positions.appendSlice(allocator, newPositions);
        }
    }

    return try positions.toOwnedSlice(allocator);
}

fn findCommonPositions(relations: []const common.Relation, point1: CellPosition, point2: CellPosition, allocator: std.mem.Allocator) ![]CellPosition {
    var cellPositions: std.ArrayList(CellPosition) = .empty;
    errdefer cellPositions.deinit(allocator);

    const x1 = point1.x;
    const x2 = point2.x;

    const y1 = point1.y;
    const y2 = point2.y;

    const newPoint1: Poisition = .{ .x = x1, .y = y2 };
    const newPoint2: Poisition = .{ .x = x2, .y = y1 };

    const newPoint1Point1Delta = @max(@abs(x1 - newPoint1.x), @abs(y1 - newPoint1.y));
    const newPoint1Point2Delta = @max(@abs(x2 - newPoint1.x), @abs(y2 - newPoint1.y));
    if (newPoint1Point1Delta > 0 and newPoint1Point2Delta > 0) {
        const newPoint1Value = try findValue(relations, newPoint1Point1Delta, newPoint1Point2Delta, point1.value, point2.value, allocator);
        try cellPositions.append(allocator, .{ .value = newPoint1Value, .x = newPoint1.x, .y = newPoint1.y });
    }

    const newPoint2Point1Delta = @max(@abs(x1 - newPoint2.x), @abs(y1 - newPoint2.y));
    const newPoint2Point2Delta = @max(@abs(x2 - newPoint2.x), @abs(y2 - newPoint2.y));
    if (newPoint2Point1Delta > 0 and newPoint2Point2Delta > 0) {
        const newPoint2Value = try findValue(relations, newPoint2Point1Delta, newPoint2Point2Delta, point1.value, point2.value, allocator);
        try cellPositions.append(allocator, .{ .value = newPoint2Value, .x = newPoint2.x, .y = newPoint2.y });
    }

    return cellPositions.toOwnedSlice(allocator);
}

fn findValue(relations: []const common.Relation, point1Delta: u64, point2Delta: u64, point1Value: usize, point2Value: usize, allocator: std.mem.Allocator) !usize {
    const point1values = try findValuesAtDelta(relations, point1Delta, point1Value, allocator);
    defer allocator.free(point1values);
    const point2values = try findValuesAtDelta(relations, point2Delta, point2Value, allocator);
    defer allocator.free(point2values);
    for (point1values) |value| {
        if (std.mem.findScalar(usize, point2values, value) != null) return value;
    }
    return error.ValueNotFound;
}

fn findValuesAtDelta(relations: []const common.Relation, delta: u64, startValue: usize, allocator: std.mem.Allocator) ![]usize {
    var visited = std.AutoHashMap(usize, void).init(allocator);
    defer visited.deinit();
    _ = try visited.getOrPut(startValue);
    var memory: std.ArrayList(usize) = .empty;
    defer memory.deinit(allocator);
    try memory.append(allocator, startValue);

    for (0..delta) |_| {
        var list: std.ArrayList(usize) = .empty;
        errdefer list.deinit(allocator);
        while (memory.pop()) |value| {
            const candidates = try findRelations(relations, value, allocator);
            defer allocator.free(candidates);
            for (candidates) |candidate| {
                const newValue = if (candidate.from == value) candidate.to else candidate.from;
                const visit = try visited.getOrPut(newValue);
                if (visit.found_existing) continue;
                try list.append(allocator, newValue);
            }
        }
        memory.deinit(allocator);
        memory = list;
    }
    return memory.toOwnedSlice(allocator);
}

fn findRelations(relations: []const common.Relation, value: usize, allocator: std.mem.Allocator) ![]common.Relation {
    var valueRelations: std.ArrayList(common.Relation) = .empty;
    errdefer valueRelations.deinit(allocator);

    for (relations) |relation| {
        if (relation.from != value and relation.to != value) continue;
        try valueRelations.append(allocator, relation);
    }

    return valueRelations.toOwnedSlice(allocator);
}
