const std = @import("std");

const Entry = struct { number: i64, count: usize };

test "part1: example is correct" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example.txt");
    const numbers = try parse(input, allocator);
    defer allocator.free(numbers);

    const actual = part1(numbers, allocator);
    try std.testing.expectEqual(186276, actual);
}

test "part2: example is correct" {
    const allocator = std.testing.allocator;
    const input = @embedFile("example.txt");
    const numbers = try parse(input, allocator);
    defer allocator.free(numbers);

    const actual = part2(numbers, allocator);
    try std.testing.expectEqual(193050, actual);
}

pub fn main(init: std.process.Init) !void {
    const content = @embedFile("data.txt");
    const numbers = try parse(content, init.gpa);
    defer init.gpa.free(numbers);
    const part1Result = try part1(numbers, init.gpa);
    const part2Result = try part2(numbers, init.gpa);

    std.debug.print("part1: {d}\n", .{part1Result});
    std.debug.print("part2: {d}\n", .{part2Result});
}

fn parse(content: []const u8, allocator: std.mem.Allocator) ![]i64 {
    var lines = std.mem.splitScalar(u8, content, '\n');
    var numbers: std.ArrayList(i64) = .empty;
    errdefer numbers.deinit(allocator);
    defer numbers.deinit(allocator);

    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, "\t\r");
        const number = try std.fmt.parseInt(i64, trimmed, 10);
        try numbers.append(allocator, number);
    }

    return try numbers.toOwnedSlice(allocator);
}

fn part1(numbers: []i64, allocator: std.mem.Allocator) !i64 {
    return try solve(numbers, allocator, higherCountFirst);
}

fn part2(numbers: []i64, allocator: std.mem.Allocator) !i64 {
    return try solve(numbers, allocator, lowerCountFirst);
}

fn solve(
    numbers: []i64,
    allocator: std.mem.Allocator,
    comptime lessThanFn: fn (void, Entry, Entry) bool,
) !i64 {
    var counts = std.AutoHashMap(i64, usize).init(allocator);
    defer counts.deinit();

    for (numbers) |number| {
        const entry = try counts.getOrPut(number);

        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }

        entry.value_ptr.* += 1;
    }

    var entries: std.ArrayList(Entry) = .empty;
    defer entries.deinit(allocator);

    var it = counts.iterator();

    while (it.next()) |entry| {
        try entries.append(allocator, .{ .number = entry.key_ptr.*, .count = entry.value_ptr.* });
    }

    std.mem.sort(Entry, entries.items, {}, lessThanFn);
    const top = entries.items[0..@min(3, entries.items.len)];

    var product: i64 = 1;
    for (top) |entry| {
        product *= entry.number;
    }
    return product;
}
fn higherCountFirst(_: void, a: Entry, b: Entry) bool {
    if (a.count == b.count) return a.number < b.number;
    return a.count > b.count;
}

fn lowerCountFirst(_: void, a: Entry, b: Entry) bool {
    if (a.count == b.count) return a.number > b.number;
    return a.count < b.count;
}
