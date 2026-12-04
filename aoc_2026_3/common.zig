const std = @import("std");

pub const Point = struct { column: i64, row: i64 };

pub fn parse(input: []const u8, allocator: std.mem.Allocator) ![][]u8 {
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

pub fn isSquare(input: u8) bool {
    return input == '#';
}
