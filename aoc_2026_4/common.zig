const std = @import("std");
const Split = struct {
    buffer: []u8,
    parts: [][]const u8,
};

pub fn evaluate(input: []const u8, allocator: std.mem.Allocator) !usize {
    if (onlyNeedsOne(input)) return 1;
    const split = try splitInMultiples(input, allocator);
    defer allocator.free(split.buffer);
    defer allocator.free(split.parts);
    const parts = split.parts;
    return parts[0].len;
}

fn splitInMultiples(input: []const u8, allocator: std.mem.Allocator) !Split {
    for (2..input.len) |multiple| {
        const result = try splitByMultiple(input, multiple, allocator);
        if (repeats(result.parts)) return result;
        allocator.free(result.parts);
        allocator.free(result.buffer);
    }
    const parts = try allocator.alloc([]const u8, 1);
    parts[0] = input;
    return .{ .buffer = &.{}, .parts = parts };
}

fn onlyNeedsOne(input: []const u8) bool {
    var count: usize = 0;
    var seen: u8 = '?';

    for (input) |value| {
        if (value != '?' and value != seen) {
            count += 1;
            seen = value;
        }
        if (count > 1) return false;
    }
    return true;
}

fn splitByMultiple(input: []const u8, multiple: usize, allocator: std.mem.Allocator) !Split {
    var split: std.ArrayList([]const u8) = .empty;
    errdefer split.deinit(allocator);

    var index: usize = 0;

    const remainder = input.len % multiple;
    const extra = if (remainder == 0) 0 else multiple - remainder;

    const extended = try allocator.alloc(u8, input.len + extra);
    errdefer allocator.free(extended);

    @memcpy(extended[0..input.len], input);
    @memset(extended[input.len..], '?');

    while (index < extended.len) : ({
        index += multiple;
    }) {
        try split.append(allocator, extended[index .. index + multiple]);
    }

    return .{ .buffer = extended, .parts = try split.toOwnedSlice(allocator) };
}

fn equal(part1: []const u8, part2: []const u8) bool {
    if (part1.len != part2.len) return false;
    for (part1, part2) |value1, value2| {
        if (value1 == '?' or value2 == '?') continue;
        if (value1 == value2) continue;
        return false;
    }
    return true;
}

fn repeats(parts: []const []const u8) bool {
    var unvisitedParts = parts;
    for (parts) |part| {
        unvisitedParts = unvisitedParts[1..];
        for (unvisitedParts) |unvisited| {
            if (!equal(part, unvisited)) return false;
        }
    }
    return true;
}
