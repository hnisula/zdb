const std = @import("std");

const Process = @import("Process.zig");
const DebugInfo = @import("DebugInfo.zig");
const model = @import("model.zig");
const StopReason = model.StopReason;
const OtherContext = @import("OtherContext.zig");

const Session = @This();

const log = std.log.scoped(.session);

const LineBreakpointEntry = std.AutoArrayHashMapUnmanaged(u64, []Process.Breakpoint);

allocator: std.mem.Allocator,
process: Process,
debug_info: DebugInfo,

// TEST
addr: u64,

line_breakpoints: std.StringHashMapUnmanaged(LineBreakpointEntry) = .{},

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

    if (addrs.len == 0) {
        log.err("Failed to set breakpoint because no addresses found for line {s}:{d}", .{ line.filepath, line.line });
        return;
    }

    const selected_addrs = selectBreakpointAddrs(addrs);
    const line_bps = try getLineBpEntry(self.allocator, &self.line_breakpoints, &line, selected_addrs.len);

    for (selected_addrs, 0..selected_addrs.len) |addr, i| {
        line_bps[i] = try self.process.setBreakpointAddr(addr);
    }
}

pub fn removeBreakpoint(self: *Session, line: model.SourceLoc) !void {
    std.log.info("Removing breakpoint: {s}:{d}", .{ line.filepath, line.line });

    const line_bps = try getLineBpEntry(self.allocator, &self.line_breakpoints, &line, null);

    for (line_bps) |bp| {
        try self.process.removeBreakpointAddr(bp);
    }
}

fn getLineBpEntry(
    allocator: std.mem.Allocator,
    map: *std.StringHashMapUnmanaged(LineBreakpointEntry),
    line: *const model.SourceLoc,
    alloc_addr_len: ?u64,
) ![]Process.Breakpoint {
    const file_entry = try map.getOrPut(allocator, line.filepath);
    if (!file_entry.found_existing) {
        file_entry.key_ptr.* = try allocator.dupe(u8, line.filepath);
        file_entry.value_ptr.* = .empty;
    }
    const line_entry = try file_entry.value_ptr.*.getOrPut(allocator, line.line);
    if (!line_entry.found_existing) {
        if (alloc_addr_len) |len| {
            line_entry.value_ptr.* = try allocator.alloc(Process.Breakpoint, len);
        }
    }

    return line_entry.value_ptr.*;
}

fn selectBreakpointAddrs(addrs: []const u64) []const u64 {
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

    return addrs[min_addr_idx..(min_addr_idx + 1)];
}

pub fn lineForAddr(self: *Session, addr: u64) !?model.Line {
    return try self.debug_info.lineForAddr(addr);
}

pub fn allVars(self: *Session, allocator: std.mem.Allocator, addr: u64) ![]model.Var {
    const mem_ctx: OtherContext = .{ . frame_base = 0, .regs = self.process.readRegs(self.process.pid) };
    return try self.debug_info.allVars(allocator, &mem_ctx, addr);
}
