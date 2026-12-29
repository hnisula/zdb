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

pub const Register = enum(u8) {
    rax = 0,
    rdx = 1,
    rcx = 2,
    rbx = 3,
    rsi = 4,
    rdi = 5,
    rbp = 6,
    rsp = 7,
    r8 = 8,
    r9 = 9,
    r10 = 10,
    r11 = 11,
    r12 = 12,
    r13 = 13,
    r14 = 14,
    r15 = 15,
    rip = 16,
    xmm0 = 17,
    xmm1 = 18,
    xmm2 = 19,
    xmm3 = 20,
    xmm4 = 21,
    xmm5 = 22,
    xmm6 = 23,
    xmm7 = 24,
    xmm8 = 25,
    xmm9 = 26,
    xmm10 = 27,
    xmm11 = 28,
    xmm12 = 29,
    xmm13 = 30,
    xmm14 = 31,
    xmm15 = 32,
    st0 = 33,
    st1 = 34,
    st2 = 35,
    st3 = 36,
    st4 = 37,
    st5 = 38,
    st6 = 39,
    st7 = 40,
    mm0 = 41,
    mm1 = 42,
    mm2 = 43,
    mm3 = 44,
    mm4 = 45,
    mm5 = 46,
    mm6 = 47,
    mm7 = 48,
    _,
};
