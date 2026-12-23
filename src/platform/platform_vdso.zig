//! Finds a function in the vDSO, the small library that Linux maps into each process (decision
//! 101). The kernel gives its address in the auxiliary vector, and its functions run in the program.
//!
//! The vDSO is an ELF image. Its dynamic section names its symbols and a hash table over them. This
//! file reads the hash table for one number alone, the count of the symbols, and then compares each
//! name. A vDSO has few symbols, and a program looks one up once.
//!
//! - `DT_HASH` states the count. The vDSO of older arm64 kernels has this table alone.
//! - `DT_GNU_HASH` gives it through the last symbol of its chains. The vDSO of Linux 7.0 on arm64 has
//!   this table alone, and Zig 0.16's std does not read it, so std makes a system call there.
//!
//! Each read is checked against the image's length, so an image that is not as expected gives null.

const std = @import("std");
const elf = std.elf;
const constants = @import("constants.zig");

/// The address of the function `name` in the vDSO at `base`, or null when it has none.
pub fn find(base: usize, name: []const u8) ?usize {
    if (base == 0) return null;
    const start: [*]const u8 = @ptrFromInt(base);
    const load = load_segment(start[0..constants.vdso_head_len]) orelse return null;
    return base + (offset_of_function(start[0..load.image_len], load, name) orelse return null);
}

/// The image's one loaded segment. An address in the image is an offset in it after
/// `offset_of(address)`.
const Load = struct {
    /// The bytes from the image's start to the segment's end.
    image_len: usize,
    address: u64,
    offset: u64,
    dynamic_offset: u64,

    /// An older kernel links its vDSO at an address near the top of memory, so the sums wrap.
    fn offset_of(self: Load, address: u64) u64 {
        return address -% self.address +% self.offset;
    }
};

/// The loaded segment and the dynamic section that the program headers in `head` name.
fn load_segment(head: []const u8) ?Load {
    const header = read(elf.Elf64_Ehdr, head, 0) orelse return null;
    if (!std.mem.eql(u8, header.e_ident[0..elf.MAGIC.len], elf.MAGIC)) return null;
    var loaded: ?elf.Elf64_Phdr = null;
    var dynamic_offset: ?u64 = null;
    for (0..@min(header.e_phnum, constants.vdso_program_headers_max)) |index| {
        const segment = read_item(elf.Elf64_Phdr, head, header.e_phoff, index) orelse return null;
        if (segment.p_type == elf.PT_LOAD and loaded == null) loaded = segment;
        if (segment.p_type == elf.PT_DYNAMIC) dynamic_offset = segment.p_offset;
    }
    const segment = loaded orelse return null;
    return .{
        .image_len = std.math.add(usize, segment.p_offset, segment.p_filesz) catch return null,
        .address = segment.p_vaddr,
        .offset = segment.p_offset,
        .dynamic_offset = dynamic_offset orelse return null,
    };
}

/// The offsets in the image of the tables that the dynamic section names. Offset 0 is the ELF header,
/// so 0 stands for a table that the section does not name.
const Tables = struct {
    strings: u64 = 0,
    symbols: u64 = 0,
    hash: u64 = 0,
    gnu_hash: u64 = 0,
};

fn tables_of(image: []const u8, load: Load) Tables {
    var tables: Tables = .{};
    for (0..constants.vdso_dynamic_entries_max) |index| {
        const entry = read_item(elf.Elf64_Dyn, image, load.dynamic_offset, index) orelse break;
        const offset = load.offset_of(entry.d_val);
        switch (entry.d_tag) {
            elf.DT_NULL => break,
            elf.DT_STRTAB => tables.strings = offset,
            elf.DT_SYMTAB => tables.symbols = offset,
            elf.DT_HASH => tables.hash = offset,
            elf.DT_GNU_HASH => tables.gnu_hash = offset,
            else => {},
        }
    }
    return tables;
}

fn offset_of_function(image: []const u8, load: Load, name: []const u8) ?usize {
    const tables = tables_of(image, load);
    if (tables.strings == 0 or tables.symbols == 0) return null;
    const count = symbol_count(image, tables) orelse return null;
    for (0..@min(count, constants.vdso_symbols_max)) |index| {
        const symbol = read_item(elf.Elf64_Sym, image, tables.symbols, index) orelse return null;
        // A symbol that the image uses and does not define has no section.
        if (symbol.st_shndx == elf.SHN_UNDEF) continue;
        if (!has_name(image, tables.strings +| symbol.st_name, name)) continue;
        const offset = load.offset_of(symbol.st_value);
        return if (offset < image.len) @intCast(offset) else null;
    }
    return null;
}

/// Whether the string at `offset`, which a zero byte ends, is `name`.
fn has_name(image: []const u8, offset: u64, name: []const u8) bool {
    if (offset >= image.len) return false;
    const text = image[@intCast(offset)..];
    return text.len > name.len and text[name.len] == 0 and std.mem.startsWith(u8, text, name);
}

/// The count of the image's symbols, from the hash table that it has.
fn symbol_count(image: []const u8, tables: Tables) ?usize {
    if (tables.hash != 0) {
        const table = read(HashHeader, image, tables.hash) orelse return null;
        return table.symbols;
    }
    if (tables.gnu_hash != 0) return gnu_symbol_count(image, tables.gnu_hash);
    return null;
}

/// The start of a `DT_HASH` table. Its chains hold one entry for each symbol.
const HashHeader = extern struct { buckets: u32, symbols: u32 };

/// The start of a `DT_GNU_HASH` table. The filter's words follow it, then a bucket for each hash,
/// then an entry for each symbol from `first_symbol` on.
const GnuHashHeader = extern struct { buckets: u32, first_symbol: u32, filter_words: u32, filter_shift: u32 };

/// One more than the last symbol that the table's chains reach. A bucket holds the first symbol of
/// its chain, and the entry of a chain's last symbol has bit 0 set. The chains stand in the order of
/// their symbols, so the chain that starts last ends last.
fn gnu_symbol_count(image: []const u8, table: u64) ?usize {
    const header = read(GnuHashHeader, image, table) orelse return null;
    const buckets = table +| @sizeOf(GnuHashHeader) +| @as(u64, header.filter_words) * @sizeOf(u64);
    var last: u32 = 0;
    for (0..@min(header.buckets, constants.vdso_buckets_max)) |index| {
        last = @max(last, read_item(u32, image, buckets, index) orelse return null);
    }
    if (last < header.first_symbol) return header.first_symbol;
    const entries = buckets +| @as(u64, header.buckets) * @sizeOf(u32);
    for (last..@as(usize, last) + constants.vdso_symbols_max) |symbol| {
        const entry = read_item(u32, image, entries, symbol - header.first_symbol) orelse return null;
        if (entry & 1 != 0) return symbol + 1;
    }
    return null;
}

/// The item `index` of the array of `T` at `offset` in `image`, or null when it ends past the image.
fn read_item(comptime T: type, image: []const u8, offset: u64, index: usize) ?T {
    return read(T, image, offset +| @as(u64, index) *| @sizeOf(T));
}

/// The `T` at `offset` in `image`, in the host's byte order, which is the vDSO's.
fn read(comptime T: type, image: []const u8, offset: u64) ?T {
    if (offset > image.len or image.len - offset < @sizeOf(T)) return null;
    return std.mem.bytesToValue(T, image[@intCast(offset)..][0..@sizeOf(T)]);
}

test {
    _ = @import("platform_vdso_test.zig");
}
