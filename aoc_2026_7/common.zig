const std = @import("std");

const Position = struct { x: i64, y: i64 };
const AtResult = struct { value: []const u8, position: Position };
pub const Vector = struct { x: i64, y: i64 };
const TranslationSet = struct { point: []const u8, vector: []const u8 };
const BetweenSet = struct { start: []const u8, end: []const u8 };
// Shared code goes here.

pub fn find(point: []const u8, memory: *std.StringHashMap([]const u8), allocator: std.mem.Allocator) !Position {
    const instruction = memory.get(point) orelse return error.InstructionNotFound;

    if (std.mem.indexOf(u8, instruction, "at") != null) {
        return try at(instruction);
    }

    if (std.mem.indexOf(u8, instruction, "from") != null) {
        const parsed = try parseFrom(instruction);
        const fromPoint = try find(parsed.point, memory, allocator);
        return calcFrom(fromPoint, parsed.vector);
    }

    if (std.mem.indexOf(u8, instruction, "between") != null) {
        const parsed = try parseBetween(instruction);
        const startPoint = try find(parsed.start, memory, allocator);
        const endPoint = try find(parsed.end, memory, allocator);
        return between(startPoint, endPoint);
    }

    return error.MethodNotFound;
}

pub fn print(position: Position, allocator: std.mem.Allocator) ![]u8 {
    return std.fmt.allocPrint(allocator, "{d},{d}", .{ position.x, position.y });
}

fn translate(start: Position, vector: Vector) Position {
    return .{ .x = start.x + vector.x, .y = start.y + vector.y };
}

fn between(start: Position, end: Position) Position {
    const vector: Vector = findBetweenVector(start, end);
    return translate(start, vector);
}

pub fn findBetweenVector(start: Position, end: Position) Vector {
    return .{ .x = @divTrunc(end.x - start.x, 2), .y = @divTrunc(end.y - start.y, 2) };
}

fn at(text: []const u8) !Position {
    return try parsePosition(text["at ".len..]);
}

fn parseBetween(text: []const u8) !BetweenSet {
    const span = text["between ".len..];
    var parts = std.mem.splitSequence(u8, span, " and ");
    const start = parts.next() orelse return error.InvalidInput;
    const end = parts.next() orelse return error.InvalidInput;
    return .{ .start = start, .end = end };
}

pub fn parseFrom(text: []const u8) !TranslationSet {
    var parts = std.mem.splitSequence(u8, text, " from ");
    const vector = parts.next() orelse return error.InvalidInput;
    const point = parts.next() orelse return error.InvalidInput;
    return .{ .point = point, .vector = vector };
}

fn calcFrom(start: Position, text: []const u8) !Position {
    const vector = try parseVector(text);
    return translate(start, vector);
}

fn parsePosition(point: []const u8) !Position {
    var parts = std.mem.splitScalar(u8, point, ',');
    const xText = parts.next() orelse return error.InvalidInput;
    const yText = parts.next() orelse return error.InvalidInput;
    return .{ .x = try parseNumber(xText), .y = try parseNumber(yText) };
}

pub fn parseVector(vector: []const u8) !Vector {
    var parts = std.mem.splitScalar(u8, vector, ',');
    const xText = parts.next() orelse return error.InvalidInput;
    const yText = parts.next() orelse return error.InvalidInput;
    return .{ .x = try parseNumber(xText), .y = try parseNumber(yText) };
}

fn parseNumber(number: []const u8) !i64 {
    return try std.fmt.parseInt(i64, number, 10);
}
