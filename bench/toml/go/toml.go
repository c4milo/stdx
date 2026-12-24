// bench-toml's Go baselines (decision 105): pelletier's go-toml and BurntSushi's toml, the two that most Go
// programs import, behind a C ABI built as a c-archive. Each call reads one document into a map, and returns
// whether the package took it.
package main

import "C"

import (
	"unsafe"

	burntsushi "github.com/BurntSushi/toml"
	pelletier "github.com/pelletier/go-toml/v2"
)

//export bench_go_toml_parse
func bench_go_toml_parse(source *C.char, length C.size_t) bool {
	var document map[string]any
	return pelletier.Unmarshal(unsafe.Slice((*byte)(unsafe.Pointer(source)), int(length)), &document) == nil
}

//export bench_burntsushi_parse
func bench_burntsushi_parse(source *C.char, length C.size_t) bool {
	var document map[string]any
	_, err := burntsushi.Decode(unsafe.String((*byte)(unsafe.Pointer(source)), int(length)), &document)
	return err == nil
}

func main() {}
