const std = @import("std");
const common = @import("common.zig");

pub const CellPosition = struct { value: usize, x: i64, y: i64 };
const Position = struct { x: i64, y: i64 };
const Vector = struct { x: i64, y: i64 };
const Orientation = struct { swap: bool, flip_x: bool, flip_y: bool };
const Transform = struct { skew: Vector, orientation: Orientation };
const Neighbors = struct {
    items: [4]usize = undefined,
    len: usize = 0,

    fn append(self: *Neighbors, id: usize) !void {
        if (self.len >= self.items.len) return error.TooManyNeighbors;
        self.items[self.len] = id;
        self.len += 1;
    }

    fn slice(self: *const Neighbors) []const usize {
        return self.items[0..self.len];
    }
};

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

    var positions: std.ArrayList(CellPosition) = .empty;
    defer positions.deinit(allocator);
    var visited: std.ArrayList(usize) = .empty;
    defer visited.deinit(allocator);
    var visitedCoordinates: std.ArrayList([]u8) = .empty;
    defer visitedCoordinates.deinit(allocator);

    const firstCorner = try getFirstCorner(relations, allocator);
    try positions.append(allocator, firstCorner);
    const firstCornerGrid = try findFromCorner(firstCorner, relations, allocator);
    defer allocator.free(firstCornerGrid);
    try positions.appendSlice(allocator, firstCornerGrid);

    var map = std.AutoHashMap(usize, Position).init(allocator);
    defer map.deinit();
    for (positions.items) |position| {
        try map.put(position.value, .{ .x = position.x, .y = position.y });
    }

    var i: usize = 0;
    while (i < positions.items.len) : (i += 1) {
        const position = positions.items[i];
        const newPositions = try findLocalCoordinates(position, &map, relations, allocator);
        defer allocator.free(newPositions);

        try positions.appendSlice(allocator, newPositions);
        for (newPositions) |newPosition| {
            try map.put(newPosition.value, .{ .x = newPosition.x, .y = newPosition.y });
        }
    }
    var localKnownCoordinates: std.ArrayList(Position) = .empty;
    defer localKnownCoordinates.deinit(allocator);

    for (knownCoordinates) |knownCoordinate| {
        const localKnown = map.get(knownCoordinate.value) orelse return error.LocalKnownCoordinateNotFound;
        try localKnownCoordinates.append(allocator, localKnown);
    }

    const transform = try findTransform(localKnownCoordinates.items, knownCoordinates);
    const localTargetCoordinate = map.get(target) orelse return error.LocalTargetCoordinateNotFound;
    const globalTargetCoordinate = convert(localTargetCoordinate, transform);
    return print(globalTargetCoordinate, allocator);
}

fn print(position: Position, allocator: std.mem.Allocator) ![]u8 {
    return std.fmt.allocPrint(allocator, "{d},{d}", .{ position.x, position.y });
}

fn findLocalCoordinates(value: CellPosition, visited: *std.AutoHashMap(usize, Position), relations: []common.Relation, allocator: std.mem.Allocator) ![]const CellPosition {
    const neighbors = try findNeighbors(value.value, relations, allocator);
    defer allocator.free(neighbors);
    const unvisited = try findUnvisited(neighbors, visited, allocator);
    defer allocator.free(unvisited);

    if (unvisited.len > 1) return error.ShouldOnlyBeOneUnvisited;
    var right: ?usize = null;
    var down: ?usize = null;
    for (neighbors) |neighbor| {
        if (std.mem.findScalar(usize, unvisited, neighbor) != null) continue;
        const position = visited.get(neighbor) orelse return error.MissingKey;
        if (position.x == value.x + 1)
            right = neighbor;
        if (position.y == value.y + 1)
            down = neighbor;
    }

    var result: std.ArrayList(CellPosition) = .empty;
    errdefer result.deinit(allocator);

    if (unvisited.len != 0) {
        const unvisitedValue = unvisited[0];
        const position = if (right == null) createRight(value, unvisitedValue) else createDown(value, unvisitedValue);
        try result.append(allocator, position);
        if (right == null)
            right = unvisitedValue;
        if (down == null)
            down = unvisitedValue;
    }

    if (right == null or down == null) return result.toOwnedSlice(allocator);

    const commonNeighbour = try findCommonNeighbor(value.value, right.?, down.?, relations, allocator);
    const commonPosition = createDownRight(value, commonNeighbour);

    try result.append(allocator, commonPosition);

    return result.toOwnedSlice(allocator);
}

fn findFromCorner(corner: CellPosition, relations: []common.Relation, allocator: std.mem.Allocator) ![]CellPosition {
    var newPositions: std.ArrayList(CellPosition) = .empty;
    errdefer newPositions.deinit(allocator);

    const neighbors = try findNeighbors(corner.value, relations, allocator);
    defer allocator.free(neighbors);
    const down = neighbors[0];
    const right = neighbors[1];
    const downRight = try findCommonNeighbor(corner.value, right, down, relations, allocator);

    const downPosition: CellPosition = createDown(corner, down);
    const rightPosition: CellPosition = createRight(corner, right);
    const downRightPosition = createDownRight(corner, downRight);

    try newPositions.append(allocator, downPosition);
    try newPositions.append(allocator, rightPosition);
    try newPositions.append(allocator, downRightPosition);

    return try newPositions.toOwnedSlice(allocator);
}

fn findCommonNeighbor(value: usize, right: usize, down: usize, relations: []common.Relation, allocator: std.mem.Allocator) !usize {
    var downNeighbors: std.ArrayList(usize) = .empty;
    defer downNeighbors.deinit(allocator);
    var rightNeighbors: std.ArrayList(usize) = .empty;
    defer rightNeighbors.deinit(allocator);
    for (relations) |relation| {
        if (relation.from == value or relation.to == value) continue;
        if (relation.from == down)
            try downNeighbors.append(allocator, relation.to);
        if (relation.from == right)
            try rightNeighbors.append(allocator, relation.to);
    }

    for (downNeighbors.items) |downNeighbor| {
        const found = std.mem.indexOfScalar(usize, rightNeighbors.items, downNeighbor) != null;
        if (found) {
            return downNeighbor;
        }
    }

    return error.CommonNeighborNotFound;
}

fn createDown(start: CellPosition, value: usize) CellPosition {
    return .{ .value = value, .x = start.x, .y = start.y + 1 };
}

fn createRight(start: CellPosition, value: usize) CellPosition {
    return .{ .value = value, .x = start.x + 1, .y = start.y };
}

fn createDownRight(start: CellPosition, value: usize) CellPosition {
    return .{ .value = value, .x = start.x + 1, .y = start.y + 1 };
}

fn findTransform(localCoordinates: []Position, globalCoordinates: []const CellPosition) !Transform {
    const local = localCoordinates[0];
    const global = globalCoordinates[0];

    const orientations = [_]Orientation{
        .{ .swap = false, .flip_x = false, .flip_y = false },
        .{ .swap = false, .flip_x = true, .flip_y = false },
        .{ .swap = false, .flip_x = false, .flip_y = true },
        .{ .swap = false, .flip_x = true, .flip_y = true },
        .{ .swap = true, .flip_x = false, .flip_y = false },
        .{ .swap = true, .flip_x = true, .flip_y = false },
        .{ .swap = true, .flip_x = false, .flip_y = true },
        .{ .swap = true, .flip_x = true, .flip_y = true },
    };

    for (orientations) |orientation| {
        const skew = computeSkew(orient(local, orientation), global);
        var success = true;
        const transform: Transform = .{ .orientation = orientation, .skew = skew };
        for (localCoordinates[1..], globalCoordinates[1..]) |localTest, globalTest| {
            const skewed = convert(localTest, transform);
            success = success and skewed.x == globalTest.x and skewed.y == globalTest.y;
        }
        if (success) return transform;
    }
    return error.TransformNotFound;
}

fn computeSkew(localCoordinate: Position, globalCoordinate: CellPosition) Vector {
    return .{ .x = globalCoordinate.x - localCoordinate.x, .y = globalCoordinate.y - localCoordinate.y };
}

fn orient(localCoordinate: Position, orientation: Orientation) Position {
    const x = if (orientation.swap) localCoordinate.y else localCoordinate.x;
    const y = if (orientation.swap) localCoordinate.x else localCoordinate.y;
    return .{ .x = if (orientation.flip_x) -x else x, .y = if (orientation.flip_y) -y else y };
}

fn convert(localCoordinate: Position, transform: Transform) Position {
    const oriented = orient(localCoordinate, transform.orientation);
    return .{ .x = oriented.x + transform.skew.x, .y = oriented.y + transform.skew.y };
}

fn getFirstCorner(relations: []const common.Relation, allocator: std.mem.Allocator) !CellPosition {
    var map = std.AutoHashMap(usize, Neighbors).init(allocator);
    defer map.deinit();
    for (relations) |relation| {
        const entry = try map.getOrPut(relation.from);
        if (!entry.found_existing) {
            entry.value_ptr.* = .{};
        }
        try entry.value_ptr.append(relation.to);
    }
    var iterator = map.iterator();
    while (iterator.next()) |entry| {
        const value = entry.value_ptr;
        const key = entry.key_ptr.*;
        if (value.len != 2) continue;
        return .{ .value = key, .x = 0, .y = 0 };
    }

    return error.CornerNotFound;
}

fn findNeighbors(value: usize, relations: []const common.Relation, allocator: std.mem.Allocator) ![]usize {
    var neighbors: std.ArrayList(usize) = .empty;

    for (relations) |relation| {
        if (relation.from != value) continue;

        try neighbors.append(allocator, relation.to);
    }

    return neighbors.toOwnedSlice(allocator);
}

fn findUnvisited(candidates: []usize, visited: *std.AutoHashMap(usize, Position), allocator: std.mem.Allocator) ![]usize {
    var unvisited: std.ArrayList(usize) = .empty;
    errdefer unvisited.deinit(allocator);

    for (candidates) |candidate| {
        if (visited.get(candidate) != null) continue;
        try unvisited.append(allocator, candidate);
    }

    return unvisited.toOwnedSlice(allocator);
}
