//! The tests of platform_vdso.zig, over images that this file writes: a vDSO's headers, its dynamic
//! section, its symbols and its names, with either hash table.

const std = @import("std");
const elf = std.elf;
const testing = std.testing;
const constants = @import("constants.zig");
const platform_vdso = @import("platform_vdso.zig");

const Table = enum { hash, gnu_hash, neither };

/// The offset of each part in the image.
const program_headers = 0x40;
const dynamic = 0x100;
const hash_table = 0x200;
const symbols = 0x300;
const strings = 0x400;
/// The offset of the function that each lookup must give.
const function = 0x500;
const image_len = 0x600;
/// The offsets of the image's other functions.
const other_function = 0x580;
const last_function = 0x590;
const dynamic_len = 0x100;
const image_align = 16;

/// The places of the image's symbols, of its dynamic entries and of its program headers.
const Symbol = enum(u32) { none, clock, wanted, getrandom, past_the_end };

/// The symbols that the hash tables count. `past_the_end` stands after them, and is no symbol.
const symbols_len = @intFromEnum(Symbol.past_the_end);
const Entry = enum { strings, symbols, table };
const Segment = enum { loaded, dynamic };

/// A `DT_HASH` table as far as a lookup reads it.
const HashTable = extern struct { buckets: u32 = 1, symbols: u32 = symbols_len };

const gnu_buckets = 2;

/// A `DT_GNU_HASH` table of every symbol but the first, with one word of filter. The chain of the
/// first bucket is `clock`, and that of the second is `wanted` and `getrandom`. Bit 0 of an entry
/// ends a chain.
const GnuHashTable = extern struct {
    bucket_count: u32 = gnu_buckets,
    first_symbol: u32 = @intFromEnum(Symbol.clock),
    filter_words: u32 = 1,
    filter_shift: u32 = 0,
    filter: [@sizeOf(u64) / @sizeOf(u32)]u32 = @splat(0),
    buckets: [gnu_buckets]u32 = .{ @intFromEnum(Symbol.clock), @intFromEnum(Symbol.wanted) },
    clock_entry: u32 = 0x11,
    wanted_entry: u32 = 0x20,
    getrandom_entry: u32 = 0x31,
};

/// The names of the image. The first symbol of an ELF image has none.
const names = "\x00__kernel_clock\x00__kernel_clock_gettime\x00__kernel_getrandom\x00__past_the_end\x00";
const wanted = "__kernel_clock_gettime";

const Image = struct {
    /// `find` reads a page before it knows the length.
    bytes: [constants.vdso_head_len]u8 align(image_align) = @splat(0),
    /// The address that the image is linked at.
    address: u64 = 0,

    fn put(image: *Image, offset: usize, value: anytype) void {
        const bytes = std.mem.asBytes(&value);
        @memcpy(image.bytes[offset..][0..bytes.len], bytes);
    }

    fn write(image: *Image, table: Table) void {
        var header = std.mem.zeroes(elf.Elf64_Ehdr);
        header.e_ident[0..elf.MAGIC.len].* = elf.MAGIC.*;
        header.e_phoff = program_headers;
        header.e_phnum = std.enums.values(Segment).len;
        image.put(0, header);
        image.put_segment(.loaded, elf.PT_LOAD, 0, image_len);
        image.put_segment(.dynamic, elf.PT_DYNAMIC, dynamic, dynamic_len);
        image.put_entry(.strings, elf.DT_STRTAB, image.address +% strings);
        image.put_entry(.symbols, elf.DT_SYMTAB, image.address +% symbols);
        image.put_table(table);
        image.put_symbol(.clock, "__kernel_clock", 1, other_function);
        image.put_symbol(.wanted, wanted, 1, function);
        image.put_symbol(.getrandom, "__kernel_getrandom", 1, last_function);
        image.put_symbol(.past_the_end, "__past_the_end", 1, last_function);
        @memcpy(image.bytes[strings..][0..names.len], names);
    }

    fn put_segment(image: *Image, segment_index: Segment, kind: u32, offset: u64, len: u64) void {
        var segment = std.mem.zeroes(elf.Elf64_Phdr);
        segment.p_type = kind;
        segment.p_offset = offset;
        segment.p_vaddr = image.address +% offset;
        segment.p_filesz = len;
        image.put(program_headers + @as(usize, @intFromEnum(segment_index)) * @sizeOf(elf.Elf64_Phdr), segment);
    }

    fn put_entry(image: *Image, entry: Entry, tag: i64, value: u64) void {
        image.put(dynamic + @as(usize, @intFromEnum(entry)) * @sizeOf(elf.Elf64_Dyn), elf.Elf64_Dyn{ .d_tag = tag, .d_val = value });
    }

    fn put_symbol(image: *Image, symbol_index: Symbol, name: []const u8, section: u16, offset: u64) void {
        var symbol = std.mem.zeroes(elf.Elf64_Sym);
        symbol.st_name = @intCast(std.mem.indexOf(u8, names, name).?);
        symbol.st_shndx = section;
        symbol.st_value = image.address +% offset;
        image.put(symbols + @as(usize, @intFromEnum(symbol_index)) * @sizeOf(elf.Elf64_Sym), symbol);
    }

    fn put_table(image: *Image, table: Table) void {
        const at = image.address +% hash_table;
        switch (table) {
            .hash => {
                image.put_entry(.table, elf.DT_HASH, at);
                image.put(hash_table, HashTable{});
            },
            .gnu_hash => {
                image.put_entry(.table, elf.DT_GNU_HASH, at);
                image.put(hash_table, GnuHashTable{});
            },
            .neither => {},
        }
    }

    fn find(image: *const Image, name: []const u8) ?usize {
        const base = @intFromPtr(&image.bytes);
        return (platform_vdso.find(base, name) orelse return null) - base;
    }
};

test "a function is found with either hash table, and a name that only starts the same is not" {
    for ([_]Table{ .hash, .gnu_hash }) |table| {
        var image: Image = .{};
        image.write(table);
        try testing.expectEqual(function, image.find(wanted));
        try testing.expectEqual(other_function, image.find("__kernel_clock"));
        try testing.expectEqual(last_function, image.find("__kernel_getrandom"));
        try testing.expectEqual(null, image.find("__kernel_clock_get"));
        try testing.expectEqual(null, image.find("__kernel_clock_getres"));
        try testing.expectEqual(null, image.find("__past_the_end"));
    }
}

test "an image that an older kernel links at the top of memory gives the same function" {
    var image: Image = .{ .address = 0xffff_ffff_ff70_0000 };
    image.write(.hash);
    try testing.expectEqual(function, image.find(wanted));
}

test "a symbol that the image does not define is no function" {
    var image: Image = .{};
    image.write(.gnu_hash);
    image.put_symbol(.wanted, wanted, elf.SHN_UNDEF, function);
    try testing.expectEqual(null, image.find(wanted));
}

test "no vDSO, no hash table and no ELF header each give null" {
    try testing.expectEqual(null, platform_vdso.find(0, wanted));
    var image: Image = .{};
    try testing.expectEqual(null, image.find(wanted));
    image.write(.neither);
    try testing.expectEqual(null, image.find(wanted));
    image.write(.hash);
    image.bytes[0] = 0;
    try testing.expectEqual(null, image.find(wanted));
}

test "an offset past the image gives null" {
    var image: Image = .{};
    image.write(.gnu_hash);
    image.put_symbol(.wanted, wanted, 1, image_len);
    try testing.expectEqual(null, image.find(wanted));
    // A chain with no end runs past the image.
    image.write(.gnu_hash);
    @memset(image.bytes[hash_table + @offsetOf(GnuHashTable, "clock_entry") .. image_len], 0);
    try testing.expectEqual(null, image.find(wanted));
    // The count of the buckets is past the image, and so is each table that an entry names.
    image.write(.gnu_hash);
    image.put(hash_table, @as(u32, std.math.maxInt(u32)));
    try testing.expectEqual(null, image.find(wanted));
    for ([_]i64{ elf.DT_STRTAB, elf.DT_SYMTAB, elf.DT_GNU_HASH }, std.enums.values(Entry)) |tag, entry| {
        image.write(.gnu_hash);
        image.put_entry(entry, tag, std.math.maxInt(u64) - 1);
        try testing.expectEqual(null, image.find(wanted));
    }
}
