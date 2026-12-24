const std = @import("std");
const zdb = @import("zdb");

const Session = zdb.Session;
const StopReason = zdb.model.StopReason;

const expectEqual = std.testing.expectEqual;

test "bp_loop_set_and_remove" {
    const filepath = "/home/hannes/code/zdb/src/samples/sample1.zig";
    var session: Session = try .init("zig-out/bin/sample1", std.testing.io, std.testing.allocator);
    defer session.deinit();

    try session.setBreakpoint(.{ .filepath = filepath, .line = 6 });
    try session.cont();

    var stop_info = try session.waitForStop();
    try expectEqual(StopReason.stopped, stop_info.reason);
    try session.cont();
    stop_info = try session.waitForStop();
    try expectEqual(StopReason.stopped, stop_info.reason);
    try session.removeBreakpoint(.{ .filepath = filepath, .line = 6 });
    try session.cont();
    stop_info = try session.waitForStop();
    try expectEqual(StopReason{ .exited = 0 }, stop_info.reason);
}
