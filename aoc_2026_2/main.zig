const std = @import("std");

const pattern: [6]u8 = "roygbv".*;
const reverse: [6]u8 = "rvbgyo".*;

test "part1: example 1" {
    const input = @embedFile("example1.txt");
    const program = input.*;
    const actual = try part1(program[0..]);
    try std.testing.expectEqual(11, actual);
}

test "part1: example 2" {
    const input = @embedFile("example2.txt");
    const program = input.*;
    const actual = try part1(program[0..]);
    try std.testing.expectEqual(30, actual);
}

test "part1: example 3" {
    const input = @embedFile("example3.txt");
    const program = input.*;
    const actual = try part1(program[0..]);
    try std.testing.expectEqual(35, actual);
}

test "part2: example 1" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2Example1.txt");
    const program = input.*;
    const actual = try part2(program[0..], allocator);
    try std.testing.expectEqual(33, actual);
}

test "part2: example 2" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2Example2.txt");
    const program = input.*;
    const actual = try part2(program[0..], allocator);
    try std.testing.expectEqual(55, actual);
}

test "part2: example 3" {
    const allocator = std.testing.allocator;
    const input = @embedFile("part2Example3.txt");
    const program = input.*;
    const actual = try part2(program[0..], allocator);
    try std.testing.expectEqual(103, actual);
}

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const program = input.*;
    const part1Result = try part1(program[0..]);
    const part2Result = try part2(program[0..], init.gpa);
    std.debug.print("part1: {d}\n", .{part1Result});
    std.debug.print("part2: {d}\n", .{part2Result});
}

fn part1(program: []const u8) !i64 {
    return try execute(program);
}

fn part2(program: []const u8, allocator: std.mem.Allocator) !i64 {
    const optimizedProgram = try optimize(program, allocator);
    defer allocator.free(optimizedProgram);
    return try execute(optimizedProgram);
}

fn execute(program: []const u8) !i64 {
    var distance: i64 = 0;
    var at = pattern[0];
    for (program) |instruction| {
        distance += try travel(at, instruction);
        at = instruction;
    }

    return distance;
}

fn optimize(program: []const u8, allocator: std.mem.Allocator) ![]u8 {
    var optimizedProgram: std.ArrayList(u8) = .empty;
    defer optimizedProgram.deinit(allocator);

    for (reverse) |char| {
        for (program) |part| {
            if (part != char) continue;
            try optimizedProgram.append(allocator, char);
        }
    }

    return optimizedProgram.toOwnedSlice(allocator);
}

fn travel(at: u8, to: u8) !i64 {
    const atIndex = std.mem.findScalar(u8, &pattern, at) orelse return error.InvalidColor;
    var toIndex = std.mem.findScalar(u8, &pattern, to) orelse return error.InvalidColor;
    if (atIndex >= toIndex)
        toIndex = toIndex + pattern.len;

    return @intCast(toIndex - atIndex);
}
