const std = @import("std");
const zdb = @import("zdb");

const Session = zdb.Session;

const log = std.log.scoped(.breakpoint_tests);

test "breakpoint_loop" {
    std.testing.log_level = .info;
    var session: Session = try .init("zig-out/bin/sample1", std.testing.io, std.testing.allocator);
    defer session.deinit();

    try session.setBreakpoint(.{ .filepath = "/home/hannes/code/zdb/src/samples/sample1.zig", .line = 6 });
    try session.cont();

    _ = try session.waitForStop();

    // var i: u64 = 0;
    // while (i < 4) : (i += 1) {
    //     const stop_reason = try session.waitForStop();
    //     std.debug.print("{s}", .{@tagName(stop_reason)});
    //     std.debug.assert(stop_reason == .stopped);
    //     try session.cont();
    // }
}
