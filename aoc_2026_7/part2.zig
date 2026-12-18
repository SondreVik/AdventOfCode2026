const std = @import("std");
const common = @import("common.zig");
const Flip = struct { point: []const u8, instruction: []const u8 };

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part2: {s}\n", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) ![]u8 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    var memory = std.StringHashMap([]const u8).init(allocator);
    defer memory.deinit();

    while (lines.next()) |line| {
        var parts = std.mem.splitSequence(u8, line, " is ");
        const point = parts.next() orelse return error.NoPoint;
        const instruction = parts.next() orelse return error.NoInstruction;
        if (std.mem.indexOfScalar(u8, instruction, 'X') != null) {
            const flipped = try flipInstruction(point, instruction, allocator);
            try memory.put(flipped.point, flipped.instruction);
        } else {
            try memory.put(point, instruction);
        }
    }

    const position = try common.find("X", &memory, allocator);

    return common.print(position, allocator);
}

fn flipInstruction(point: []const u8, instruction: []const u8, allocator: std.mem.Allocator) !Flip {
    if (std.mem.indexOf(u8, instruction, "at") != null) {
        return .{ .instruction = instruction, .point = point };
    }

    if (std.mem.indexOf(u8, instruction, "from") != null) {
        return try flipFrom(point, instruction, allocator);
    }

    return error.MethodNotFound;
}

fn flipFrom(point: []const u8, instruction: []const u8, allocator: std.mem.Allocator) !Flip {
    const from = try common.parseFrom(instruction);
    const vector = try common.parseVector(from.vector);
    const negatedVector = negateVector(vector);
    const vecStr = try printVector(negatedVector, allocator);
    defer allocator.free(vecStr);
    const newInstruction = try std.fmt.allocPrint(allocator, "{s} from {s}", .{ vecStr, point });
    return .{ .instruction = newInstruction, .point = from.point };
}

fn negateVector(vector: common.Vector) common.Vector {
    return .{ .x = -1 * vector.x, .y = -1 * vector.y };
}

fn printVector(vector: common.Vector, allocator: std.mem.Allocator) ![]u8 {
    return try std.fmt.allocPrint(allocator, "{d},{d}", .{ vector.x, vector.y });
}
