const std = @import("std");
const Program = struct { commands: [][]const u8 };

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("data.txt");
    const result = try solve(input, init.gpa);
    std.debug.print("part1: {d}", .{result});
}

pub fn solve(input: []const u8, allocator: std.mem.Allocator) !i64 {
    const commands = try parse(input, allocator);
    defer allocator.free(commands);
    const programs = try createPrograms(commands, 3, allocator);
    defer freePrograms(programs, allocator);

    var seen = std.AutoHashMap(i64, void).init(allocator);
    defer seen.deinit();

    var sum: i64 = 0;
    for (programs) |program| {
        const value = try executeProgram(program, allocator);
        const entry = try seen.getOrPut(value);
        if (!entry.found_existing) {
            sum += value;
        }
    }
    return sum;
}

fn createPrograms(input: [][]const u8, max_steps: usize, allocator: std.mem.Allocator) ![]Program {
    var programs: std.ArrayList(Program) = .empty;
    errdefer {
        for (programs.items) |program| {
            allocator.free(program.commands);
        }
        programs.deinit(allocator);
    }
    if (input.len == 0 or max_steps == 0) return programs.toOwnedSlice(allocator);

    for (1..(max_steps + 1)) |step| {
        const batch = try createPermutations(input, step, allocator);
        errdefer freePrograms(batch, allocator);

        try programs.appendSlice(allocator, batch);
        allocator.free(batch);
    }

    return try programs.toOwnedSlice(allocator);
}

fn freePrograms(programs: []Program, allocator: std.mem.Allocator) void {
    for (programs) |program| {
        allocator.free(program.commands);
    }
    allocator.free(programs);
}

fn createPermutations(input: [][]const u8, max_steps: usize, allocator: std.mem.Allocator) ![]Program {
    if (max_steps == 0) {
        const programs = try allocator.alloc(Program, 1);
        programs[0] = .{ .commands = &.{} };
        return programs;
    }
    if (input.len == 0) return &.{};

    var programs: std.ArrayList(Program) = .empty;
    errdefer {
        for (programs.items) |program| {
            allocator.free(program.commands);
        }
        programs.deinit(allocator);
    }

    const suffixes = try createPermutations(input, max_steps - 1, allocator);
    defer freePrograms(suffixes, allocator);
    for (input) |part| {
        for (suffixes) |suffix| {
            const commands = try allocator.alloc([]const u8, max_steps);
            errdefer allocator.free(commands);

            commands[0] = part;
            @memcpy(commands[1..], suffix.commands);
            try programs.append(allocator, .{ .commands = commands });
        }
    }

    return try programs.toOwnedSlice(allocator);
}

fn parse(input: []const u8, allocator: std.mem.Allocator) ![][]const u8 {
    var result: std.ArrayList([]const u8) = .empty;
    errdefer result.deinit(allocator);

    var commands = std.mem.tokenizeAny(u8, input, " \t\n");
    while (commands.next()) |command| {
        try result.append(allocator, command);
    }
    return try result.toOwnedSlice(allocator);
}

fn executeProgram(program: Program, allocator: std.mem.Allocator) !i64 {
    var memory: []u8 = try allocator.dupe(u8, "0");
    defer allocator.free(memory);

    for (program.commands) |command| {
        const next = try executeCommand(memory, command, allocator);
        allocator.free(memory);
        memory = next;
    }

    return try std.fmt.parseInt(i64, memory, 10);
}

fn executeCommand(line: []u8, command: []const u8, allocator: std.mem.Allocator) ![]u8 {
    const unpacked: []const u8 = unpack(command);
    if (std.mem.eql(u8, unpacked, "oct")) return toOct(line, allocator);
    if (std.mem.eql(u8, unpacked, "bksp")) return backSpace(line, allocator);
    if (std.mem.indexOf(u8, unpacked, "->")) |arrow| {
        const from = unpacked[0..arrow];
        const to = unpacked[arrow + 2 ..];
        return replace(line, from, to, allocator);
    }
    if (unpacked[0] == '*') return multiply(line, unpacked[1..], allocator);
    if (unpacked[0] == '/') return divide(line, unpacked[1..], allocator);
    if (isNumber(unpacked)) return append(line, unpacked[0], allocator);
    return error.UnknownCommand;
}

fn isNumber(command: []const u8) bool {
    return command.len == 1;
}

fn unpack(command: []const u8) []const u8 {
    return command[1 .. command.len - 1];
}

fn append(line: []const u8, char: u8, allocator: std.mem.Allocator) ![]u8 {
    var result: std.ArrayList(u8) = .empty;
    errdefer result.deinit(allocator);

    if (line.len == 1 and line[0] == '0') {
        try result.append(allocator, char);
        return try result.toOwnedSlice(allocator);
    }
    try result.appendSlice(allocator, line);
    try result.append(allocator, char);

    return try result.toOwnedSlice(allocator);
}

fn multiply(line: []const u8, char: []const u8, allocator: std.mem.Allocator) ![]u8 {
    const number: i64 = try std.fmt.parseInt(i64, char, 10);
    const lineNumber: i64 = try std.fmt.parseInt(i64, line, 10);
    const answer = lineNumber * number;
    return std.fmt.allocPrint(allocator, "{d}", .{answer});
}

fn divide(line: []const u8, char: []const u8, allocator: std.mem.Allocator) ![]u8 {
    const number: i64 = try std.fmt.parseInt(i64, char, 10);
    const lineNumber: i64 = try std.fmt.parseInt(i64, line, 10);
    const answer = @divTrunc(lineNumber, number);
    return std.fmt.allocPrint(allocator, "{d}", .{answer});
}

fn replace(line: []const u8, from: []const u8, to: []const u8, allocator: std.mem.Allocator) ![]u8 {
    return try std.mem.replaceOwned(u8, allocator, line, from, to);
}

fn toOct(line: []const u8, allocator: std.mem.Allocator) ![]u8 {
    const lineNumber: i64 = try std.fmt.parseInt(i64, line, 10);
    return std.fmt.allocPrint(allocator, "{o}", .{lineNumber});
}

fn backSpace(line: []const u8, allocator: std.mem.Allocator) ![]u8 {
    if (line.len <= 1) return allocator.dupe(u8, "0");
    return allocator.dupe(u8, line[0 .. line.len - 1]);
}
