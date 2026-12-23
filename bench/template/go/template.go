// bench-template's Go baselines (decision 102): html/template of the standard library, templ and
// quicktemplate, behind a C ABI built as a c-archive. Each call writes one page a number of times
// into a buffer that the library keeps, as a server that reuses its buffers does.
package main

import "C"

import (
	"bytes"
	"context"
	"embed"
	"html/template"
	"unsafe"
)

type person struct {
	ID               uint32
	Name, Slug, Note string
}

type tablePage struct {
	Title string
	Rows  []person
}

type textPage struct{ Text string }

type customer struct{ Name string }

type item struct {
	Name  string
	Count uint32
	Price string
}

type orderPage struct {
	Number   uint32
	Customer customer
	IsLate   bool
	Note     string
	Items    []item
}

// The names of the libraries and of the pages, in the order that template_baselines.zig gives.
const (
	htmlTemplate = iota
	templLibrary
	quickTemplate
)

const (
	tableName = iota
	textName
	orderName
)

//go:embed html_table.html html_text.html html_order.html
var files embed.FS

var (
	pages  = template.Must(template.ParseFS(files, "*.html"))
	table  tablePage
	text   textPage
	order  orderPage
	buffer bytes.Buffer
)

// go_template_add_person adds a row to the page `table`.
//
//export go_template_add_person
func go_template_add_person(id C.uint, name *C.char, nameLen C.int, slug *C.char, slugLen C.int, note *C.char, noteLen C.int) {
	table.Rows = append(table.Rows, person{uint32(id), C.GoStringN(name, nameLen), C.GoStringN(slug, slugLen), C.GoStringN(note, noteLen)})
}

// go_template_set_text gives the page `text` its text, and the page `table` its title.
//
//export go_template_set_text
func go_template_set_text(title *C.char, titleLen C.int, value *C.char, valueLen C.int) {
	table.Title = C.GoStringN(title, titleLen)
	text.Text = C.GoStringN(value, valueLen)
}

// go_template_set_order gives the page `order` its values, but for its items.
//
//export go_template_set_order
func go_template_set_order(number C.uint, name *C.char, nameLen C.int, isLate C.int, note *C.char, noteLen C.int) {
	order = orderPage{uint32(number), customer{C.GoStringN(name, nameLen)}, isLate != 0, C.GoStringN(note, noteLen), nil}
}

// go_template_add_item adds an item to the page `order`.
//
//export go_template_add_item
func go_template_add_item(name *C.char, nameLen C.int, count C.uint, price *C.char, priceLen C.int) {
	order.Items = append(order.Items, item{C.GoStringN(name, nameLen), uint32(count), C.GoStringN(price, priceLen)})
}

// go_template_write writes the page `times` times, each over the one before, and returns the length
// of the page, or -1 when the library refuses it.
//
//export go_template_write
func go_template_write(library C.int, page C.int, times C.int) C.longlong {
	for range int(times) {
		buffer.Reset()
		if err := write(int(library), int(page)); err != nil {
			return -1
		}
	}
	return C.longlong(buffer.Len())
}

// go_template_copy copies the page that the last go_template_write wrote to output.
//
//export go_template_copy
func go_template_copy(output *C.uchar, outputLen C.size_t) {
	copy(unsafe.Slice((*byte)(unsafe.Pointer(output)), int(outputLen)), buffer.Bytes())
}

func write(library, page int) error {
	switch library {
	case htmlTemplate:
		return writeHTML(page)
	case templLibrary:
		return writeTempl(page)
	default:
		writeQuick(page)
		return nil
	}
}

func writeHTML(page int) error {
	switch page {
	case tableName:
		return pages.ExecuteTemplate(&buffer, "html_table.html", &table)
	case textName:
		return pages.ExecuteTemplate(&buffer, "html_text.html", &text)
	default:
		return pages.ExecuteTemplate(&buffer, "html_order.html", &order)
	}
}

func writeTempl(page int) error {
	switch page {
	case tableName:
		return templTable(&table).Render(context.Background(), &buffer)
	case textName:
		return templText(&text).Render(context.Background(), &buffer)
	default:
		return templOrder(&order).Render(context.Background(), &buffer)
	}
}

func writeQuick(page int) {
	switch page {
	case tableName:
		writequickTable(&buffer, &table)
	case textName:
		writequickText(&buffer, &text)
	default:
		writequickOrder(&buffer, &order)
	}
}

func main() {}
