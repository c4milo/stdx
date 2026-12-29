//! bench-xml's Rust baselines (decision 109) behind a C ABI. Each call checks that the bytes are UTF-8, since
//! each crate takes a `str` or trusts its caller, and reads one document. It returns whether the crate took it.

use quick_xml::events::Event;
use quick_xml::name::ResolveResult;
use quick_xml::reader::NsReader;
use quick_xml::XmlVersion;
use std::hint::black_box;

/// # Safety
/// `source` points to `len` bytes that outlive the call.
unsafe fn text<'a>(source: *const u8, len: usize) -> Option<&'a str> {
    std::str::from_utf8(std::slice::from_raw_parts(source, len)).ok()
}

fn namespace_len(namespace: &ResolveResult) -> usize {
    match namespace {
        ResolveResult::Bound(name) => name.0.len(),
        _ => 0,
    }
}

/// Reads the length of each name, value and text, with the references in a value replaced, and adds them.
fn read_events(text: &str) -> Result<usize, quick_xml::Error> {
    let mut reader = NsReader::from_str(text);
    let mut sum = 0;
    loop {
        let (namespace, event) = reader.read_resolved_event()?;
        match event {
            Event::Start(tag) | Event::Empty(tag) => {
                sum += tag.name().0.len() + namespace_len(&namespace);
                for attribute in tag.attributes() {
                    let attribute = attribute?;
                    let (namespace, _) = reader.resolver().resolve_attribute(attribute.key);
                    // A value that names an entity of the document type is an error here, and counts as nothing.
                    let value_len = attribute.normalized_value(XmlVersion::Implicit1_0).map_or(0, |value| value.len());
                    sum += attribute.key.0.len() + namespace_len(&namespace) + value_len;
                }
            }
            Event::End(tag) => sum += tag.name().0.len() + namespace_len(&namespace),
            Event::Text(content) => sum += content.xml10_content().len(),
            Event::Eof => return Ok(sum),
            _ => sum += 1,
        }
    }
}

/// # Safety
/// `source` points to `len` bytes that outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_quick_xml_parse(source: *const u8, len: usize) -> bool {
    let Some(text) = text(source, len) else { return false };
    black_box(read_events(text)).is_ok()
}

/// # Safety
/// `source` points to `len` bytes that outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_roxmltree_parse(source: *const u8, len: usize) -> bool {
    let Some(text) = text(source, len) else { return false };
    let options = roxmltree::ParsingOptions { allow_dtd: true, ..Default::default() };
    black_box(&roxmltree::Document::parse_with_options(text, options)).is_ok()
}

/// # Safety
/// `source` points to `len` bytes that outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_simdxml_parse(source: *const u8, len: usize) -> bool {
    let Some(text) = text(source, len) else { return false };
    black_box(&simdxml::parse(text.as_bytes())).is_ok()
}
