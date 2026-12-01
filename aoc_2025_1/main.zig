const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;

    const content = try std.Io.Dir.cwd().readFileAlloc(io, "example.txt", allocator, .unlimited);
    defer allocator.free(content);

    std.debug.print("{s}\n", .{content});
}
