const std = @import("std");

const zdb = @import("zdb");
const Session = zdb.Session;

const log = std.log.scoped(.bp);

pub const std_options: std.Options = .{
    .log_level = .debug,
};

pub fn main(init: std.process.Init) !void {
    var session: Session = try .init("zig-out/bin/sample1", init.io, init.gpa);
    defer session.deinit();

    try session.setBreakpoint(.{ .filepath = "/home/hannes/code/zdb/src/samples/sample1.zig", .line = 6 });

    try session.cont();

    var i: u64 = 0;
    while (i < 4) : (i += 1) {
        const stop_info = try session.waitForStop();
        const line = try session.lineForAddr(stop_info.addr);
        if (line == null) {
            log.err("Line stopped at not found", .{});
        }
        log.info("Stopped at: {s}:{d} (reason: {s})", .{ line.?.file, line.?.line, @tagName(stop_info.reason) });
        std.debug.assert(stop_info.reason == .stopped);
        try session.cont();
    }

    var stop_info = try session.waitForStop();
    while (stop_info.reason != .exited) {
        log.err("Didn't finish omg (real reason: {s})", .{@tagName(stop_info.reason)});
        const line = try session.lineForAddr(stop_info.addr);
        log.info("Stopped at: {s}:{d} (reason: {s})", .{ line.?.file, line.?.line, @tagName(stop_info.reason) });
        try session.cont();
        stop_info = try session.waitForStop();
    }
    log.info("Exited", .{});
}
