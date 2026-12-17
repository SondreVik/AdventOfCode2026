const std = @import("std");

const main_days = [_]u8{ 1, 2 };
const split_days = [_]u8{ 3, 4, 5, 6, 7 };

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const check = b.step("check", "Check if all days compile");

    for (main_days) |day| {
        const mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("aoc_2026_{d}/main.zig", .{day})),
            .target = target,
            .optimize = optimize,
        });

        const exe_name = b.fmt("day{d}", .{day});
        check.dependOn(&b.addExecutable(.{ .name = exe_name, .root_module = mod }).step);
        check.dependOn(&b.addTest(.{ .root_module = mod }).step);

        const exe = b.addExecutable(.{ .name = exe_name, .root_module = mod });
        const run_step = b.step(exe_name, b.fmt("Run day {d}", .{day}));
        run_step.dependOn(&b.addRunArtifact(exe).step);

        const tests = b.addTest(.{ .root_module = mod });
        const test_step = b.step(b.fmt("day{d}-test", .{day}), b.fmt("Run day {d} tests", .{day}));
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }

    for (split_days) |day| {
        const part1_mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("aoc_2026_{d}/part1.zig", .{day})),
            .target = target,
            .optimize = optimize,
        });
        const part2_mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("aoc_2026_{d}/part2.zig", .{day})),
            .target = target,
            .optimize = optimize,
        });
        const test_mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("aoc_2026_{d}/test.zig", .{day})),
            .target = target,
            .optimize = optimize,
        });

        const part1_name = b.fmt("day{d}-part1", .{day});
        const part2_name = b.fmt("day{d}-part2", .{day});

        check.dependOn(&b.addExecutable(.{ .name = part1_name, .root_module = part1_mod }).step);
        check.dependOn(&b.addExecutable(.{ .name = part2_name, .root_module = part2_mod }).step);
        check.dependOn(&b.addTest(.{ .root_module = test_mod }).step);

        const part1_exe = b.addExecutable(.{ .name = part1_name, .root_module = part1_mod });
        const run_part1 = b.step(part1_name, b.fmt("Run day {d} part 1", .{day}));
        run_part1.dependOn(&b.addRunArtifact(part1_exe).step);

        const part2_exe = b.addExecutable(.{ .name = part2_name, .root_module = part2_mod });
        const run_part2 = b.step(part2_name, b.fmt("Run day {d} part 2", .{day}));
        run_part2.dependOn(&b.addRunArtifact(part2_exe).step);

        const unit_tests = b.addTest(.{ .root_module = test_mod });
        const test_step = b.step(b.fmt("day{d}-test", .{day}), b.fmt("Run day {d} tests", .{day}));
        test_step.dependOn(&b.addRunArtifact(unit_tests).step);
    }
}
