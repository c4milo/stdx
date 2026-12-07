// Records the bytes that Charm's log v2.0.1 writes, for the vectors of decision 94. It uses the API
// that Charm's README and `go doc` give, and reads no file of Charm's source (decision 9).
//
// It writes two files into the directory that its one argument names:
//   - charm_records.tsv: one record for each format, color profile and case. The columns are the
//     format, the profile, the case and the record, the last in Go's %q quotes.
//   - charm_values.tsv: the field "s" of one value, with no colors. The columns are the value,
//     then the record in text, in logfmt and in JSON, each in Go's %q quotes.
//
// From this directory, with the modules that go.sum names in the module cache:
//
//	go run . ../../src/log/testdata
//
// A record with a caller names this file and a line of emit. A change that moves those lines
// changes the records, and the tests of src/log name the lines.
package main

import (
	"bytes"
	"errors"
	"fmt"
	"math"
	"os"
	"path/filepath"
	"strings"
	"time"

	"charm.land/log/v2"
	"github.com/charmbracelet/colorprofile"
)

// The time of each record: 2026-12-06T17:04:05.123Z.
var fixed = time.Date(2026, 12, 6, 17, 4, 5, 123_000_000, time.UTC)

type setup struct {
	timestamp bool
	caller    bool
	prefix    string
	with      []any
}

type record struct {
	name    string
	setup   setup
	level   string
	message any
	fields  []any
}

var formatters = []struct {
	name string
	f    log.Formatter
}{{"text", log.TextFormatter}, {"logfmt", log.LogfmtFormatter}, {"json", log.JSONFormatter}}

var profiles = []struct {
	name string
	p    colorprofile.Profile
}{
	{"notty", colorprofile.NoTTY},
	{"ascii", colorprofile.Ascii},
	{"ansi", colorprofile.ANSI},
	{"ansi256", colorprofile.ANSI256},
	{"truecolor", colorprofile.TrueColor},
}

func newLogger(buffer *bytes.Buffer, formatter log.Formatter, profile colorprofile.Profile, s setup) *log.Logger {
	logger := log.NewWithOptions(buffer, log.Options{
		TimeFunction:    func(time.Time) time.Time { return fixed },
		Level:           log.DebugLevel,
		Prefix:          s.prefix,
		ReportTimestamp: s.timestamp,
		ReportCaller:    s.caller,
		Formatter:       formatter,
	})
	logger.SetColorProfile(profile)
	if len(s.with) > 0 {
		logger = logger.With(s.with...)
	}
	return logger
}

func emit(logger *log.Logger, r record) {
	switch r.level {
	case "debug":
		logger.Debug(r.message, r.fields...)
	case "info":
		logger.Info(r.message, r.fields...)
	case "warn":
		logger.Warn(r.message, r.fields...)
	case "error":
		logger.Error(r.message, r.fields...)
	case "print":
		logger.Print(r.message, r.fields...)
	}
}

func records() []record {
	full := setup{timestamp: true, caller: true, prefix: "api"}
	return []record{
		{"level-debug", setup{}, "debug", "served", nil},
		{"level-info", setup{}, "info", "served", nil},
		{"level-warn", setup{}, "warn", "served", nil},
		{"level-error", setup{}, "error", "served", nil},
		{"level-print", setup{}, "print", "served", nil},
		{"timestamp", setup{timestamp: true}, "info", "served", nil},
		{"caller", setup{caller: true}, "info", "served", nil},
		{"prefix", setup{prefix: "api"}, "info", "served", nil},
		{"prefix-space", setup{prefix: "a b"}, "info", "served", nil},
		{"prefix-escape", setup{prefix: "a\x1bb"}, "info", "m", nil},
		{"prefix-newline", setup{prefix: "a\nb"}, "info", "m", nil},
		{"full", full, "info", "served", []any{"worker", 3, "status", 200, "path", "/a b"}},
		{"full-print", full, "print", "served", []any{"status", 200}},
		{"full-error", full, "error", "no route", []any{"err", errors.New("boom")}},
		{"with", setup{with: []any{"worker", 3}}, "info", "served", []any{"status", 200}},
		{"empty-info", setup{}, "info", "", nil},
		{"empty-print", setup{}, "print", "", nil},
		{"message-space", setup{}, "info", "request done", nil},
		{"message-empty", setup{}, "info", "", []any{"a", 1}},
		{"message-quote", setup{}, "info", `say "hi"`, nil},
		{"message-newline", setup{}, "info", "two\nlines", nil},
		{"bool", setup{}, "info", "x", []any{"t", true, "f", false}},
		{"ints", setup{}, "info", "x", []any{"zero", 0, "neg", -7, "max", int64(math.MaxInt64), "umax", uint64(math.MaxUint64), "min", int64(math.MinInt64)}},
		{"float", setup{}, "info", "x", []any{"f", 1.5}},
		{"str-empty", setup{}, "info", "x", []any{"s", ""}},
		{"str-plain", setup{}, "info", "x", []any{"s", "plain"}},
		{"str-space", setup{}, "info", "x", []any{"s", "a b"}},
		{"str-quote", setup{}, "info", "x", []any{"s", `say "hi"`}},
		{"str-equals", setup{}, "info", "x", []any{"s", "a=b"}},
		{"str-backslash", setup{}, "info", "x", []any{"s", `back\slash`}},
		{"str-tab", setup{}, "info", "x", []any{"s", "tab\there"}},
		{"str-newline", setup{}, "info", "x", []any{"s", "line\nfeed"}},
		{"str-multiline", setup{}, "info", "x", []any{"s", "one\ntwo\nthree", "after", 1}},
		{"str-cr", setup{}, "info", "x", []any{"s", "a\rb"}},
		{"str-nul-esc", setup{}, "info", "x", []any{"s", "\x00\x1b[31m"}},
		{"str-del", setup{}, "info", "x", []any{"s", "\x7f"}},
		{"str-c1", setup{}, "info", "x", []any{"s", "\u0080\u009f"}},
		{"str-unicode", setup{}, "info", "x", []any{"s", "é€😀"}},
		{"str-invalid", setup{}, "info", "x", []any{"s", "\xff\xfe"}},
		{"str-html", setup{}, "info", "x", []any{"s", "<a&b>"}},
		{"str-long", setup{}, "info", "x", []any{"s", strings.Repeat("a", 64)}},
		{"key-space", setup{}, "info", "x", []any{"a b", 1}},
		{"key-equals", setup{}, "info", "x", []any{"a=b", 1}},
		{"key-reserved", setup{}, "info", "x", []any{"level", "mine", "msg", "mine"}},
		{"nil", setup{}, "info", "x", []any{"n", nil}},
		{"error-value", setup{}, "info", "x", []any{"err", errors.New("a b")}},
		{"odd-keyvals", setup{}, "info", "x", []any{"lonely"}},
		{"duplicate-key", setup{with: []any{"k", 1}}, "info", "x", []any{"k", 2}},
	}
}

// Each ASCII byte and some other characters between "a" and "b", then values that test a rule
// of one format.
func values() []string {
	var all []string
	for b := 0; b < 0x80; b++ {
		all = append(all, "a"+string([]byte{byte(b)})+"b")
	}
	for _, r := range []rune{0x85, 0xa0, 0xad, 0x300, 0x301, 0x378, 0x200b, 0x200e, 0x2028, 0x2029, 0xfeff, 0xfffd, 0xe000, 0x10ffff, 0xe9} {
		all = append(all, "a"+string(r)+"b")
	}
	return append(all, "́", "-", "#", "", "null", "true", "1", "a\"", "\"", "\\",
		"a b\\c", "a\"b\\c", "a\x1b b", "a  b", "\U0001F600 x",
		"a\xc2", "a\xed\xa0\x80b", "a\xe2\x82b", "a\xf0\x9f\x98b", "a\xf0\x80\x80b", "a\xc0\xafb",
		"a\x80\x80b", "a\xffb")
}

func writeRecords(path string) error {
	var out bytes.Buffer
	for _, f := range formatters {
		for _, p := range profiles {
			// logfmt and JSON write no color, which the two ends of the profiles show.
			if f.name != "text" && p.name != "notty" && p.name != "truecolor" {
				continue
			}
			for _, r := range records() {
				var buffer bytes.Buffer
				emit(newLogger(&buffer, f.f, p.p, r.setup), r)
				fmt.Fprintf(&out, "%s\t%s\t%s\t%q\n", f.name, p.name, r.name, buffer.String())
			}
		}
	}
	return os.WriteFile(path, out.Bytes(), 0o644)
}

func writeValues(path string) error {
	var out bytes.Buffer
	for _, value := range values() {
		fmt.Fprintf(&out, "%q", value)
		for _, f := range formatters {
			var buffer bytes.Buffer
			logger := log.NewWithOptions(&buffer, log.Options{Formatter: f.f})
			logger.SetColorProfile(colorprofile.NoTTY)
			logger.Print("", "s", value)
			fmt.Fprintf(&out, "\t%q", buffer.String())
		}
		fmt.Fprintln(&out)
	}
	return os.WriteFile(path, out.Bytes(), 0o644)
}

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintln(os.Stderr, "usage: go run . <directory>")
		os.Exit(2)
	}
	directory := os.Args[1]
	if err := writeRecords(filepath.Join(directory, "charm_records.tsv")); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if err := writeValues(filepath.Join(directory, "charm_values.tsv")); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
