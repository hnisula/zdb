const std = @import("std");
const builtin = @import("builtin");

const OtherContext = struct {
    frame_base: u64,
    regs: []u64,

    pub fn readReg(self: *OtherContext, reg: u8) u64 {
        return self.regs[reg];
    }

    pub fn readMem(self: *OtherContext, addr: u64, size: u64) []const u8 {
        _ = self;
        return @as([*]const u8, @ptrFromInt(addr))[0..size];
    }

    pub fn readMemU64(self: *OtherContext, addr: u64, size: u64) u64 {
        return std.mem.readInt(u64, self.readMem(addr, size), builtin.cpu.arch.endian());
    }
};
