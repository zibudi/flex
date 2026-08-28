const std = @import("std");

const version = "2.6.4";

const sources: []const []const u8 = &.{
    "buf.c",   "ccl.c",    "dfa.c",           "ecs.c",     "filter.c",
    "gen.c",   "main.c",   "misc.c",          "nfa.c",     "options.c",
    "regex.c", "scan.c",   "scanflags.c",     "scanopt.c", "skel.c",
    "sym.c",   "tables.c", "tables_shared.c", "tblcmp.c",  "yylex.c",
    "parse.c",
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // flex runs m4 with execvp, so a bare name is resolved on PATH, and the M4
    // environment variable overrides it either way.
    const m4 = b.option([]const u8, "M4", "name or path of the m4 to run") orelse "m4";

    const upstream = b.dependency("flex-generated-src", .{});

    const exe = b.addExecutable(.{
        .name = "flex",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    b.installArtifact(exe);

    exe.root_module.addCMacro("VERSION", "\"" ++ version ++ "\"");
    exe.root_module.addCMacro("HAVE_ASSERT_H", "");
    exe.root_module.addCMacro("HAVE_LIMITS_H", "");
    exe.root_module.addCMacro("HAVE_NETINET_IN_H", "");
    exe.root_module.addCMacro("M4", b.fmt("\"{f}\"", .{std.zig.fmtString(m4)}));

    exe.root_module.addIncludePath(upstream.path("src"));
    exe.root_module.addCSourceFiles(.{ .root = upstream.path("src"), .files = sources });
}
