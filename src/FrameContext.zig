const std = @import("std");
const builtin = @import("builtin");

const Registers = @import("model.zig").Registers;

const FrameContext = @This();

frame_base: u64,
regs: Registers,

pub fn readMem(self: *FrameContext, addr: u64, size: u64) []const u8 {
    _ = self;
    return @as([*]const u8, @ptrFromInt(addr))[0..size];
}

pub fn readMemU64(self: *FrameContext, addr: u64, size: u64) u64 {
    return std.mem.readInt(u64, self.readMem(addr, size), builtin.cpu.arch.endian());
}
