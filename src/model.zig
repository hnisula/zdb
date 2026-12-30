const std = @import("std");
const builtin = @import("builtin");

pub const StopReason = union(enum) {
    stopped,
    exited: u8,
    continued,
    terminated, // By a signal
};

pub const WaitError = error{
    InvalidChild,
    Interrupted,
};

pub const AddrRange = struct {
    low: u64,
    high: u64,
};

// TODO: Move out of here?
pub const SourceLoc = struct {
    filepath: []const u8,
    line: u64,
    column: u64 = 0,
};

pub const Line = struct {
    addr: u64,
    line: u64,
    column: u64,
    file: []const u8,
    is_stmt: bool,
    prologue_end: bool,
    end_sequence: bool,
};

pub const Source = struct {
    text: []const u8,
};

pub const Unit = struct {
    offset: u64, // Some debug format internal value (e.g. byte offset in DWARF)
    name: []const u8,
    ranges: []const AddrRange,
};

pub const Function = struct {
    name: []const u8,
};

pub const VarKind = enum {
    global,
    local,
    arg,
};

pub const Var = struct {
    name: []const u8,
    kind: VarKind,
    type: *const Type,
    level: u32,
    value: []const u8, // TODO: Fix after knowing better

};

pub const TypeKind = enum {
    primitive,
    @"struct",
    @"enum",
    @"union",
    array,
    function,
};

pub const TypeEncoding = enum {
    signed,
    unsigned,
};

pub const Type = struct {
    name: []const u8,
    kind: TypeKind,
    bit_size: u32,
    byte_size: u16,
    is_const: bool,
    members: ?[]Type,
    encoding: TypeEncoding,
};

pub const Registers = switch (builtin.cpu.arch) {
    .x86_64 => struct {
        rax: u64,
        rbx: u64,
        rcx: u64,
        rdx: u64,
        rbp: u64,
        rsi: u64,
        rdi: u64,
        rsp: u64,
        r8: u64,
        r9: u64,
        r10: u64,
        r11: u64,
        r12: u64,
        r13: u64,
        r14: u64,
        r15: u64,
        rip: u64,
    },
    else => unreachable,
};
