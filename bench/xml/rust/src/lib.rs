//! bench-xml's Rust baselines (decisions 109 and 111) behind a C ABI. Each call that parses checks that the bytes are
//! UTF-8, since each crate takes a `str` or trusts its caller, and reads one document. It returns whether the crate took
//! it.

use quick_xml::events::{BytesEnd, BytesStart, BytesText, Event};
use quick_xml::name::ResolveResult;
use quick_xml::reader::NsReader;
use quick_xml::{Writer, XmlVersion};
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

/// A `Part` of bench/xml/xml_writer.zig.
#[repr(C)]
pub struct Part {
    kind: std::ffi::c_int,
    name: *const u8,
    name_len: usize,
    value: *const u8,
    value_len: usize,
}

const START_ELEMENT: std::ffi::c_int = 0;
const ATTRIBUTE: std::ffi::c_int = 1;
const TEXT: std::ffi::c_int = 2;
const END_ELEMENT: std::ffi::c_int = 3;

impl Part {
    // The benchmark's parser gave each name and value, and checked that it is UTF-8.
    fn name(&self) -> &str {
        unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(self.name, self.name_len)) }
    }

    fn value(&self) -> &str {
        unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(self.value, self.value_len)) }
    }
}

/// Writes each part, with an element that has no content as one tag.
fn write_parts(parts: &[Part], output: &mut &mut [u8]) -> std::io::Result<()> {
    let mut writer = Writer::new(output);
    let mut index = 0;
    while index < parts.len() {
        let part = &parts[index];
        index += 1;
        match part.kind {
            START_ELEMENT => {
                let mut tag = BytesStart::new(part.name());
                while index < parts.len() && parts[index].kind == ATTRIBUTE {
                    tag.push_attribute((parts[index].name(), parts[index].value()));
                    index += 1;
                }
                let is_empty = parts.get(index).is_some_and(|next| next.kind == END_ELEMENT);
                index += is_empty as usize;
                writer.write_event(if is_empty { Event::Empty(tag) } else { Event::Start(tag) })?;
            }
            TEXT => writer.write_event(Event::Text(BytesText::new(part.value())))?,
            _ => writer.write_event(Event::End(BytesEnd::new(part.name())))?,
        }
    }
    Ok(())
}

/// # Safety
/// `parts` points to `count` parts, and `output` to `capacity` bytes. All of them outlive the call.
#[no_mangle]
pub unsafe extern "C" fn bench_quick_xml_write(parts: *const Part, count: usize, output: *mut u8, capacity: usize) -> usize {
    let mut left = std::slice::from_raw_parts_mut(output, capacity);
    match write_parts(std::slice::from_raw_parts(parts, count), &mut left) {
        Ok(()) => capacity - left.len(),
        Err(_) => 0,
    }
}
