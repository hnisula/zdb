const std = @import("std");
const zdb = @import("zdb");

const Session = zdb.Session;

test "breakpoint_loop" {
    var session: Session = try .init("zig-out/bin/sample1", std.testing.io, std.testing.allocator);
    defer session.deinit();

    try session.setBreakpoint(.{ .filepath = "/home/hannes/code/zdb/src/samples/sample1.zig", .line = 13 });
    try session.cont();
}
