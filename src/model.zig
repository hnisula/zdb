const std = @import("std");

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
