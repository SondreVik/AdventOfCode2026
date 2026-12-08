const std = @import("std");
const Split = struct {
    buffer: []u8,
    parts: [][]const u8,
};

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part1: {d}", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !usize {
    var sum: usize = 0;
    var matrix = std.mem.splitScalar(u8, input, '\n');

    while (matrix.next()) |value| {
        const line = std.mem.trimEnd(u8, value, "\r");
        if (line.len == 0) continue;
        sum += try evaluate(line, allocator);
    }

    return sum;
}

fn evaluate(input: []const u8, allocator: std.mem.Allocator) !usize {
    if (onlyNeedsOne(input)) return 1;
    const split = try splitInMultiples(input, allocator);
    defer allocator.free(split.buffer);
    defer allocator.free(split.parts);
    const parts = split.parts;

    const partCount = parts[0].len;
    var charCount: usize = 0;
    for (parts) |part| {
        const partCharCount = countChars(part);
        if (charCount > partCharCount) continue;
        charCount = partCharCount;
    }
    if (partCount == charCount) return charCount;
    const partial = try findPartialPattern(parts, allocator);
    defer allocator.free(partial);
    return partial.len;
}

fn calculate(input: []u8, allocator: std.mem.Allocator, charIndex: usize, chars: []u8) usize {
    var partial = try findPartialPattern(input, allocator);
    defer allocator.free(partial);
    const charCount = countChars(partial);
    if (partial.len == charCount) return charCount;
    for (partial, 0..) |val, index| {
        if (val != '?') continue;
        partial[index] = chars[charIndex % chars.len];
        break;
    }
    return calculate(partial, allocator, charIndex + 1, chars);
}

fn characters(input: []const u8, allocator: std.mem.Allocator) ![]u8 {
    var seen = [_]bool{false} * *256;
    var chars: std.ArrayList(u8) = .empty;
    errdefer chars.deinit(allocator);

    for (input) |char| {
        if (seen[char]) continue;
        seen[char] = true;
        try chars.append(allocator, char);
    }

    return try chars.toOwnedSlice(allocator);
}

fn findPartialPattern(input: []const []const u8, allocator: std.mem.Allocator) ![]u8 {
    const pattern = try allocator.alloc(u8, input[0].len);
    @memset(pattern, '?');

    for (input) |part| {
        for (part, pattern) |value, *slot| {
            if (slot.* == '?') slot.* = value;
        }
    }
    return pattern;
}

fn countChars(part: []const u8) usize {
    var count: usize = 0;

    for (part) |value| {
        if (value == '?') continue;
        count += 1;
    }

    return count;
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

fn findMultiples(input: []const u8, allocator: std.mem.Allocator) []usize {
    const length = input.len;
    var multiples: std.ArrayList(usize) = .empty;
    errdefer multiples.deinit(allocator);

    for (input, 0..) |_, index| {
        if (index < 1) continue;
        const multiple = index + 1;
        if (length % multiple != 0) continue;
        multiples.append(allocator, multiple);
    }

    return multiples.toOwnedSlice(allocator);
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
