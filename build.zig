const std = @import("std");

pub fn build(b: *std.Build) void {
    const t = b.standardTargetOptions(.{});
    const o = b.standardOptimizeOption(.{});

    // core module
    const core_module = b.createModule(.{ .root_source_file = b.path("src/root.zig"), .target = t, .optimize = o });

    // zdb executable
    const main_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = t,
        .optimize = o,
        .imports = &.{.{ .name = "zdb", .module = core_module }},
    });
    const zdb = b.addExecutable(.{ .name = "zdb", .root_module = main_module });
    b.installArtifact(zdb);

    // test
    const tests = b.addTest(.{ .name = "test", .root_module = core_module });
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&b.addRunArtifact(tests).step);

    // test tasks?
    const test_artifact = b.addInstallArtifact(tests, .{ .dest_dir = .{ .override = .{ .custom = "tests" } } });
    const install_test_step = b.step("install_test", "Create test binaries for debugging");
    install_test_step.dependOn(&test_artifact.step);

    // sample1
    const sample1_module = b.createModule(.{
        .root_source_file = b.path("src/samples/sample1.zig"),
        .target = t,
        .optimize = o,
    });
    const sample1_exe = b.addExecutable(.{
        .name = "sample1",
        .root_module = sample1_module,
    });
    b.installArtifact(sample1_exe);

    // bp_func_sample
    const bp_func_sample_module = b.createModule(.{
        .root_source_file = b.path("src/samples/bp_func_sample.zig"),
        .target = t,
        .optimize = o,
    });
    const bp_func_sample_exe = b.addExecutable(.{
        .name = "bp_func_sample",
        .root_module = bp_func_sample_module,
    });
    b.installArtifact(bp_func_sample_exe);

    // run-test
    const run_test_module = b.createModule(.{
        .root_source_file = b.path("src/run_test.zig"),
        .target = t,
        .optimize = o,
    });
    const run_test = b.addExecutable(.{
        .name = "run-test",
        .root_module = run_test_module,
    });
    const run_test_cmd = b.addRunArtifact(run_test);
    b.installArtifact(run_test);
    const run_test_step = b.step("run-test", "Run run-test");
    run_test_step.dependOn(&run_test_cmd.step);

    // breakpoint tests
    const breakpoint_tests_module = b.createModule(.{
        .root_source_file = b.path("src/tests/breakpoint_tests.zig"),
        .target = t,
        .optimize = o,
        .imports = &.{.{ .name = "zdb", .module = core_module }},
    });
    const breakpoint_tests = b.addTest(.{ .name = "breakpoint-tests", .root_module = breakpoint_tests_module });
    const breakpoint_tests_step = b.step("breakpoint-tests", "Run breakpoint tests");
    breakpoint_tests_step.dependOn(&b.addRunArtifact(breakpoint_tests).step);

    // TEMP? breakpoint program (for testing with better output and errors)
    const bp_module = b.createModule(.{
        .root_source_file = b.path("src/tests/bp.zig"),
        .target = t,
        .optimize = o,
        .imports = &.{.{ .name = "zdb", .module = core_module }},
    });
    const bp_exe = b.addExecutable(.{
        .name = "bp",
        .root_module = bp_module,
    });
    const bp_step = b.step("bp", "Run bp test program");
    bp_step.dependOn(&b.addInstallArtifact(bp_exe, .{}).step);
    bp_step.dependOn(&b.addRunArtifact(bp_exe).step);
    bp_step.dependOn(&b.addInstallArtifact(bp_func_sample_exe, .{}).step);

    // check (separate modules so they don't collide with the emitting compiles)
    const check_main = b.createModule(.{ .root_source_file = b.path("src/main.zig"), .target = t, .optimize = o });
    const check_sample1 = b.createModule(.{ .root_source_file = b.path("src/samples/sample1.zig"), .target = t, .optimize = o });
    const check_run_test = b.createModule(.{ .root_source_file = b.path("src/run_test.zig"), .target = t, .optimize = o });
    const check_breakpoint_tests = b.createModule(.{
        .root_source_file = b.path("src/tests/breakpoint_tests.zig"),
        .target = t,
        .optimize = o,
    });

    const check = b.step("check", "Analyze everything (no emit)");
    check.dependOn(&b.addExecutable(.{ .name = "check-zdb", .root_module = check_main }).step);
    check.dependOn(&b.addTest(.{ .name = "check-test", .root_module = check_main }).step);
    check.dependOn(&b.addExecutable(.{ .name = "check-sample1", .root_module = check_sample1 }).step);
    check.dependOn(&b.addExecutable(.{ .name = "check-run-test", .root_module = check_run_test }).step);
    check.dependOn(&b.addTest(.{ .name = "breakpoint-tests", .root_module = check_breakpoint_tests }).step);
}
