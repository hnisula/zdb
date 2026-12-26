const std = @import("std");

const zdb = @import("zdb");
const Session = zdb.Session;
const model = zdb.model;

const log = std.log.scoped(.bp);

pub const std_options: std.Options = .{
    .log_level = .debug,
};

pub fn main(init: std.process.Init) !void {
    var session: Session = try .init("zig-out/bin/bp_func_sample", init.io, init.gpa);
    defer session.deinit();

    const loc: model.SourceLoc = .{ .filepath = "/home/hannes/code/zdb/src/samples/bp_func_sample.zig", .line = 3 };
    try session.setBreakpoint(loc);

    try session.cont();

    const stop_info = try session.waitForStop();
    const line = try session.lineForAddr(stop_info.addr);
    if (line == null) {
        log.err("Line stopped at not found", .{});
        return;
    }
    log.info("Stopped at: {s}:{d} (reason: {s})", .{ line.?.file, line.?.line, @tagName(stop_info.reason) });
    // std.debug.assert(stop_info.reason == .stopped);

    const vars = try session.allVars(init.gpa, stop_info.addr);
    defer init.gpa.free(vars);

    for (vars) |v| {
        log.debug("var {s} ({s})", .{v.name, v.type.name});
    }

    try session.removeBreakpoint(loc);

    try session.cont();

    log.info("Exited", .{});
}
