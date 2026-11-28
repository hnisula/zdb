const std = @import("std");

const Process = @import("Process.zig");
const DebugInfo = @import("DebugInfo.zig");
const model = @import("model.zig");
const StopReason = model.StopReason;

const Session = @This();

allocator: std.mem.Allocator,
process: Process,
debug_info: DebugInfo,

// TEST
addr: u64,

line_breakpoints: std.StringHashMapUnmanaged(std.AutoArrayHashMapUnmanaged(u64, []Process.Breakpoint)) = .{},

const ZdbError = error{
    FileNotFound,
    LineNotFound,
};

pub const StopInfo = struct {
    addr: u64,
    reason: model.StopReason,
};

pub fn init(exe_path: []const u8, io: std.Io, gpa: std.mem.Allocator) !Session {
    return .{
        .allocator = gpa,
        .debug_info = try .init(io, gpa, exe_path),
        .process = try .launch(exe_path), // TODO: Don't launch at init?
        .addr = 0,
    };
}

pub fn deinit(self: *Session) void {
    var line_bp_it = self.line_breakpoints.iterator();
    while (line_bp_it.next()) |file_entry| {
        self.allocator.free(file_entry.key_ptr.*);
        for (file_entry.value_ptr.*.values()) |line_entry| {
            self.allocator.free(line_entry);
        }
        file_entry.value_ptr.*.deinit(self.allocator);
    }
    self.line_breakpoints.deinit(self.allocator);
    self.debug_info.deinit();
}

pub fn cont(self: *Session) !void {
    try self.process.cont();
}

pub fn waitForStop(self: *Session) !StopInfo {
    const reason = try self.process.waitForStop();
    var addr: u64 = 0;

    if (reason == .stopped) {
        addr = try self.process.readPc();
    }

    return .{ .addr = addr, .reason = reason };
}

pub fn setBreakpoint(self: *Session, line: model.SourceLoc) !void {
    std.log.info("Setting breakpoint: {s}:{d}", .{ line.filepath, line.line });

    const addrs = try self.debug_info.addrsForLine(self.allocator, line);
    defer self.allocator.free(addrs);

    // NOTE: This will miss inlining and some other optimization techniques
    // The more reliable way would be to have the per function information (if inlined and maybe more) and then
    // decide if it should be handled differently
    var min_addr: u64 = std.math.maxInt(u64);
    var min_addr_idx: u64 = 0;
    for (addrs, 0..addrs.len) |addr, i| {
        if (addr < min_addr) {
            min_addr = addr;
            min_addr_idx = i;
        }
    }

    const file_entry = try self.line_breakpoints.getOrPut(self.allocator, line.filepath);
    if (!file_entry.found_existing) {
        file_entry.key_ptr.* = try self.allocator.dupe(u8, line.filepath);
        file_entry.value_ptr.* = .empty;
    }
    const line_entry = try file_entry.value_ptr.*.getOrPut(self.allocator, line.line);
    if (!line_entry.found_existing) {
        line_entry.value_ptr.* = try self.allocator.alloc(Process.Breakpoint, addrs.len);
    }

    line_entry.value_ptr.*[min_addr_idx] = try self.process.setBreakpointAddr(min_addr);
}

pub fn lineForAddr(self: *Session, addr: u64) !?model.Line {
    return try self.debug_info.lineForAddr(addr);
}
