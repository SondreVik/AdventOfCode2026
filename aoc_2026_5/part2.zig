const std = @import("std");
const common = @import("common.zig");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part2: {d}", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !i64 {
    const commands = try common.parse(input, allocator);
    defer allocator.free(commands);
    return try calculate(commands, allocator);
}

pub fn calculate(commands: [][]const u8, allocator: std.mem.Allocator) !i64 {
    var queue: std.ArrayList([]u8) = .empty;
    defer {
        for (queue.items) |display| {
            allocator.free(display);
        }
        queue.deinit(allocator);
    }

    {
        const initial = try allocator.dupe(u8, "0");
        errdefer allocator.free(initial);
        try queue.append(allocator, initial);
    }

    var seen = std.StringHashMap(void).init(allocator);
    defer seen.deinit();

    var index: usize = 0;
    while (index < queue.items.len) : (index += 1) {
        const display = queue.items[index];
        for (commands) |command| {
            const result = try common.executeCommand(display, command, allocator);
            errdefer allocator.free(result);

            if (result.len > 4) {
                allocator.free(result);
                continue;
            }
            const hash = try seen.getOrPut(result);
            if (hash.found_existing) {
                allocator.free(result);
                continue;
            }
            try queue.append(allocator, result);
        }
    }

    var sum: i64 = 0;

    for (queue.items) |display| {
        sum += try std.fmt.parseInt(i64, display, 10);
    }

    return sum;
}
