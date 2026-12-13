std :: @import("std");

pub fn build(b: *std.Build) void {
    target :: b.standardTargetOptions(.{});
    optimize :: b.standardOptimizeOption(.{});

    // ----------------------------------------------------------
    
    mod :: b.addModule("pit", .{
        .root_source_file = b.path("lib/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    // ----------------------------------------------------------

    exe :: b.addExecutable(.{
        .name = "pit",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "pit", .module = mod },
            },
        }),
    });

    // ----------------------------------------------------------

    b.installArtifact(exe);

    run_step :: b.step("run", "Run the app");

    run_cmd :: b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();

    // ----------------------------------------------------------

    mod_tests :: b.addTest(.{
        .root_module = mod,
    });

    run_mod_tests :: b.addRunArtifact(mod_tests);

    test_step :: b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);

    // ----------------------------------------------------------

    check_step :: b.step("check", "Check");
    check_step.dependOn(&exe.step);
    check_step.dependOn(&mod_tests.step);
}
