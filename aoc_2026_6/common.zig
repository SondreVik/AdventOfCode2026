const std = @import("std");
pub const Relation = struct { from: usize, to: usize };

pub fn parse(input: []const u8, allocator: std.mem.Allocator, singular: ?bool) ![]Relation {
    var relations: std.ArrayList(Relation) = .empty;
    defer relations.deinit(allocator);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |value| {
        const line = std.mem.trimEnd(u8, value, "\r");
        if (line.len == 0) continue;
        const newRelations = try parseLine(line, allocator, singular);
        defer allocator.free(newRelations);
        try relations.appendSlice(allocator, newRelations);
    }
    return relations.toOwnedSlice(allocator);
}

fn parseLine(line: []const u8, allocator: std.mem.Allocator, singular: ?bool) ![]Relation {
    const isSingular = singular orelse false;
    var relations: std.ArrayList(Relation) = .empty;
    errdefer relations.deinit(allocator);

    const dash = std.mem.indexOfScalar(u8, line, '-') orelse return error.MissingDash;
    const from = try std.fmt.parseInt(usize, line[0..dash], 10);
    var neighbors = std.mem.splitScalar(u8, line[dash + 1 ..], ',');

    while (neighbors.next()) |neighbor| {
        const to: usize = try std.fmt.parseInt(usize, neighbor, 10);
        try relations.append(allocator, .{ .from = from, .to = to });
        if (!isSingular)
            try relations.append(allocator, .{ .from = to, .to = from });
    }

    return relations.toOwnedSlice(allocator);
}
