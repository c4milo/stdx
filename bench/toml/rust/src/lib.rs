//! bench-toml's Rust baselines (decision 105) behind a C ABI. Each call checks that the bytes are UTF-8,
//! since each crate takes a `str`, reads one document into the crate's own tree, and frees it. It
//! returns whether the crate took the document.

use std::hint::black_box;

/// # Safety
/// `source` points to `len` bytes that outlive the call.
unsafe fn text<'a>(source: *const u8, len: usize) -> Option<&'a str> {
    std::str::from_utf8(std::slice::from_raw_parts(source, len)).ok()
}

/// # Safety
/// `source` points to `len` bytes that outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_toml_spanner_parse(source: *const u8, len: usize) -> bool {
    let Some(text) = text(source, len) else { return false };
    let arena = toml_spanner::Arena::new();
    let document = toml_spanner::parse(text, &arena);
    black_box(&document).is_ok()
}

/// # Safety
/// `source` points to `len` bytes that outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_rust_toml_parse(source: *const u8, len: usize) -> bool {
    let Some(text) = text(source, len) else { return false };
    black_box(&text.parse::<toml::Table>()).is_ok()
}

/// # Safety
/// `source` points to `len` bytes that outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_toml_edit_parse(source: *const u8, len: usize) -> bool {
    let Some(text) = text(source, len) else { return false };
    black_box(&text.parse::<toml_edit::DocumentMut>()).is_ok()
}
