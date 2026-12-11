const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("libaoc", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const fetch_exe = b.addExecutable(.{
        .name = "fetch",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/fetch.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "libaoc", .module = mod }},
        }),
    });
    b.installArtifact(fetch_exe);

    const test_filters = b.option(
        []const []const u8,
        "test-filter",
        "Skip tests that do not match any filter",
    ) orelse &.{};

    const unit_tests = b.addTest(.{
        .root_module = mod,
        .filters = test_filters,
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);

    const check = b.step("check", "Check if it compiles");
    const lib_check = b.addLibrary(.{
        .name = "libaoc",
        .root_module = mod,
    });

    check.dependOn(&lib_check.step);
}
