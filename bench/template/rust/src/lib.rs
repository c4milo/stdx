//! bench-template's Rust baselines: askama, whose pages the compiler reads, and MiniJinja and
//! Handlebars, which read them when the program starts. Each call writes one page a number of times
//! into a buffer that the library keeps, as a server that reuses its buffers does.

use askama::Template;
use serde::Serialize;
use std::hint::black_box;

#[derive(Serialize)]
struct Person {
    id: u32,
    name: String,
    slug: String,
    note: String,
}

#[derive(Default, Serialize, Template)]
#[template(path = "askama_table.html")]
struct TablePage {
    title: String,
    rows: Vec<Person>,
}

#[derive(Default, Serialize, Template)]
#[template(path = "askama_text.html")]
struct TextPage {
    text: String,
}

#[derive(Default, Serialize)]
struct Customer {
    name: String,
}

#[derive(Serialize)]
struct Item {
    name: String,
    count: u32,
    price: String,
}

#[derive(Default, Serialize, Template)]
#[template(path = "askama_order.html")]
struct OrderPage {
    number: u32,
    customer: Customer,
    is_late: bool,
    note: Option<String>,
    items: Vec<Item>,
}

/// The data of the pages, the templates that a library read, and the page that it wrote last.
pub struct State {
    table: TablePage,
    text: TextPage,
    order: OrderPage,
    minijinja: minijinja::Environment<'static>,
    handlebars: handlebars::Handlebars<'static>,
    askama_page: String,
    page: Vec<u8>,
    is_askama: bool,
}

const PAGES: [&str; 3] = ["table.html", "text.html", "order.html"];
const MINIJINJA: [&str; 3] = [
    include_str!("../templates/minijinja_table.html"),
    include_str!("../templates/minijinja_text.html"),
    include_str!("../templates/minijinja_order.html"),
];
const HANDLEBARS: [&str; 3] = [
    include_str!("../templates/handlebars_table.html"),
    include_str!("../templates/handlebars_text.html"),
    include_str!("../templates/handlebars_order.html"),
];

unsafe fn text_of(text: *const u8, len: usize) -> String {
    String::from_utf8(std::slice::from_raw_parts(text, len).to_vec()).unwrap()
}

/// The state with no data. The caller keeps it until the program ends.
#[no_mangle]
pub extern "C" fn rust_template_new() -> *mut State {
    let mut minijinja = minijinja::Environment::new();
    let mut handlebars = handlebars::Handlebars::new();
    for (index, name) in PAGES.into_iter().enumerate() {
        minijinja.add_template(name, MINIJINJA[index]).unwrap();
        handlebars.register_template_string(name, HANDLEBARS[index]).unwrap();
    }
    Box::into_raw(Box::new(State {
        table: TablePage::default(),
        text: TextPage::default(),
        order: OrderPage::default(),
        minijinja,
        handlebars,
        askama_page: String::new(),
        page: Vec::new(),
        is_askama: false,
    }))
}

/// Adds a row to the page `table`.
#[no_mangle]
pub unsafe extern "C" fn rust_template_add_person(state: *mut State, id: u32, name: *const u8, name_len: usize, slug: *const u8, slug_len: usize, note: *const u8, note_len: usize) {
    (*state).table.rows.push(Person { id, name: text_of(name, name_len), slug: text_of(slug, slug_len), note: text_of(note, note_len) });
}

/// Gives the page `text` its text, and the page `table` its title.
#[no_mangle]
pub unsafe extern "C" fn rust_template_set_text(state: *mut State, title: *const u8, title_len: usize, text: *const u8, text_len: usize) {
    (*state).table.title = text_of(title, title_len);
    (*state).text.text = text_of(text, text_len);
}

/// Gives the page `order` its values, but for its items.
#[no_mangle]
pub unsafe extern "C" fn rust_template_set_order(state: *mut State, number: u32, name: *const u8, name_len: usize, is_late: bool, note: *const u8, note_len: usize) {
    let customer = Customer { name: text_of(name, name_len) };
    (*state).order = OrderPage { number, customer, is_late, note: Some(text_of(note, note_len)), items: Vec::new() };
}

/// Adds an item to the page `order`.
#[no_mangle]
pub unsafe extern "C" fn rust_template_add_item(state: *mut State, name: *const u8, name_len: usize, count: u32, price: *const u8, price_len: usize) {
    (*state).order.items.push(Item { name: text_of(name, name_len), count, price: text_of(price, price_len) });
}

/// Writes the page `times` times, each over the one before, and returns the length of the page.
/// `library` is 0 for askama, 1 for MiniJinja and 2 for Handlebars.
#[no_mangle]
pub unsafe extern "C" fn rust_template_write(state: *mut State, library: u32, page: usize, times: u32) -> usize {
    let state = &mut *state;
    state.is_askama = library == 0;
    for _ in 0..times {
        state.askama_page.clear();
        state.page.clear();
        match page {
            0 => write(library, page, black_box(&state.table), &state.minijinja, &state.handlebars, &mut state.askama_page, &mut state.page),
            1 => write(library, page, black_box(&state.text), &state.minijinja, &state.handlebars, &mut state.askama_page, &mut state.page),
            _ => write(library, page, black_box(&state.order), &state.minijinja, &state.handlebars, &mut state.askama_page, &mut state.page),
        }
        black_box(&state.askama_page);
        black_box(&state.page);
    }
    page_of(state).len()
}

fn write<Page: Template + Serialize>(library: u32, page: usize, data: &Page, minijinja: &minijinja::Environment, handlebars: &handlebars::Handlebars, text: &mut String, bytes: &mut Vec<u8>) {
    match library {
        0 => data.render_into(text).unwrap(),
        1 => minijinja.get_template(PAGES[page]).unwrap().render_captured_to(minijinja::Value::from(minijinja::value::Serde(data)), bytes).map(|_| ()).unwrap(),
        _ => handlebars.render_to_write(PAGES[page], data, bytes).unwrap(),
    }
}

fn page_of(state: &State) -> &[u8] {
    if state.is_askama { state.askama_page.as_bytes() } else { &state.page }
}

/// Copies the page that the last `rust_template_write` wrote to `output`.
#[no_mangle]
pub unsafe extern "C" fn rust_template_copy(state: *const State, output: *mut u8, output_len: usize) {
    std::slice::from_raw_parts_mut(output, output_len).copy_from_slice(page_of(&*state));
}
