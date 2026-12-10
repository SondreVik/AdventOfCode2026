const std = @import("std");

const part_template =
    \\const std = @import("std");
    \\
    \\pub fn main(init: std.process.Init) !void {{
    \\    const input = @embedFile("data.txt");
    \\    const result = try solve(input, init.gpa);
    \\    std.debug.print("part{d}: {{d}}\n", .{{result}});
    \\}}
    \\
    \\pub fn solve(_: []const u8, _: std.mem.Allocator) !i64 {{
    \\    return error.NotImplemented;
    \\}}
    \\
;

pub fn main(init: std.process.Init) !void {
    var args = try init.minimal.args.iterateAllocator(init.gpa);
    defer args.deinit();
    _ = args.skip();

    const day_text = args.next() orelse usage();
    if (args.next() != null) usage();
    for (day_text) |digit| {
        if (!std.ascii.isDigit(digit)) usage();
    }
    const day = std.fmt.parseInt(u8, day_text, 10) catch usage();
    if (day < 1 or day > 25) usage();

    var name_buffer: [16]u8 = undefined;
    const name = try std.fmt.bufPrint(&name_buffer, "aoc_2026_{d}", .{day});
    const io = init.io;
    const cwd = std.Io.Dir.cwd();
    cwd.createDir(io, name, .default_dir) catch |err| switch (err) {
        error.PathAlreadyExists => {
            std.debug.print("{s} already exists.\n", .{name});
            std.process.exit(1);
        },
        else => return err,
    };
    errdefer cwd.deleteTree(io, name) catch |err| {
        std.debug.print("Could not remove incomplete scaffold {s}: {s}\n", .{ name, @errorName(err) });
    };

    var dir = try cwd.openDir(io, name, .{});
    defer dir.close(io);
    try dir.writeFile(io, .{ .sub_path = "part1.zig", .data = std.fmt.comptimePrint(part_template, .{1}) });
    try dir.writeFile(io, .{ .sub_path = "part2.zig", .data = std.fmt.comptimePrint(part_template, .{2}) });
    try dir.writeFile(io, .{ .sub_path = "common.zig", .data = "// Shared code goes here.\n" });
    try dir.writeFile(io, .{ .sub_path = "test.zig", .data = "// Add tests using example.txt once the puzzle example is available.\n" });
    try dir.writeFile(io, .{ .sub_path = "data.txt", .data = "" });
    try dir.writeFile(io, .{ .sub_path = "example.txt", .data = "" });
    std.debug.print("Created {s}/\n", .{name});
}

fn usage() noreturn {
    std.debug.print("Usage: zig run new_day.zig -- <day 1-25>\n", .{});
    std.process.exit(1);
}
