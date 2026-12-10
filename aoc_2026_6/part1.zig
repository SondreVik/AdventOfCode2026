const std = @import("std");

const Cell = struct { value: usize, neighbors: std.ArrayList(usize) };
const Relation = struct { from: usize, to: usize };

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part1: {d}\n", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !usize {
    const cells = try parse(input, allocator);
    defer freeCells(cells, allocator);
    return try evaluateCells(cells, allocator);
}

fn parse(input: []const u8, allocator: std.mem.Allocator) ![]Cell {
    var relations: std.ArrayList(Relation) = .empty;
    defer relations.deinit(allocator);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |value| {
        const line = std.mem.trimEnd(u8, value, "\r");
        if (line.len == 0) continue;
        const newRelations = try parseLine(line, allocator);
        defer allocator.free(newRelations);
        try relations.appendSlice(allocator, newRelations);
    }

    return createCells(relations.items, allocator);
}

fn parseLine(line: []const u8, allocator: std.mem.Allocator) ![]Relation {
    var relations: std.ArrayList(Relation) = .empty;
    errdefer relations.deinit(allocator);

    const dash = std.mem.indexOfScalar(u8, line, '-') orelse return error.MissingDash;
    const from = try std.fmt.parseInt(usize, line[0..dash], 10);
    var neighbors = std.mem.splitScalar(u8, line[dash + 1 ..], ',');

    while (neighbors.next()) |neighbor| {
        const to: usize = try std.fmt.parseInt(usize, neighbor, 10);
        try relations.append(allocator, .{ .from = from, .to = to });
        try relations.append(allocator, .{ .from = to, .to = from });
    }

    return relations.toOwnedSlice(allocator);
}

fn freeCells(cells: []const Cell, allocator: std.mem.Allocator) void {
    for (cells) |cell| {
        var neighbors = cell.neighbors;
        neighbors.deinit(allocator);
    }
    allocator.free(cells);
}

fn evaluateCells(cells: []const Cell, allocator: std.mem.Allocator) !usize {
    if (cells.len == 1) return cells[0].value;
    const loners = try findLoners(cells, allocator);
    defer allocator.free(loners);

    const reducedCells = try reduceCells(cells, loners, allocator);
    defer freeCells(reducedCells, allocator);

    return evaluateCells(reducedCells, allocator);
}

fn findLoners(cells: []const Cell, allocator: std.mem.Allocator) ![]usize {
    var loners: std.ArrayList(usize) = .empty;
    errdefer loners.deinit(allocator);

    for (cells) |cell| {
        if (cell.neighbors.items.len >= 4) continue;
        try loners.append(allocator, cell.value);
    }

    return loners.toOwnedSlice(allocator);
}

fn reduceCells(cells: []const Cell, loners: []const usize, allocator: std.mem.Allocator) ![]Cell {
    var reducedCells: std.ArrayList(Cell) = .empty;
    errdefer {
        for (reducedCells.items) |*cell| {
            cell.neighbors.deinit(allocator);
        }
        reducedCells.deinit(allocator);
    }

    for (cells) |cell| {
        if (std.mem.findScalar(usize, loners, cell.value) != null) continue;

        var reduced: Cell = .{ .value = cell.value, .neighbors = .empty };
        errdefer reduced.neighbors.deinit(allocator);

        for (cell.neighbors.items) |neighbor| {
            if (std.mem.findScalar(usize, loners, neighbor) != null) continue;
            try reduced.neighbors.append(allocator, neighbor);
        }
        try reducedCells.append(allocator, reduced);
    }

    return reducedCells.toOwnedSlice(allocator);
}

fn createCells(relations: []const Relation, allocator: std.mem.Allocator) ![]Cell {
    var cellsById = std.AutoHashMap(usize, Cell).init(allocator);
    defer cellsById.deinit();
    errdefer {
        var iterator = cellsById.valueIterator();
        while (iterator.next()) |cell| {
            cell.neighbors.deinit(allocator);
        }
    }

    var cells: std.ArrayList(Cell) = .empty;
    errdefer cells.deinit(allocator);

    for (relations) |relation| {
        const cell = try cellsById.getOrPut(relation.from);
        if (!cell.found_existing) {
            cell.value_ptr.* = .{ .value = relation.from, .neighbors = .empty };
        }
        try cell.value_ptr.neighbors.append(allocator, relation.to);
    }

    var iterator = cellsById.valueIterator();
    while (iterator.next()) |cell| {
        try cells.append(allocator, cell.*);
    }

    return cells.toOwnedSlice(allocator);
}
