// bench-toml's baseline in C++ (decision 105): toml++. The call reads one document into the library's own
// tree and frees it, and returns whether the library took the document.
#include <cstddef>
#include <string_view>

#include <toml++/toml.hpp>

extern "C" bool bench_tomlplusplus_parse(const char *source, std::size_t len) {
  try {
    return !toml::parse(std::string_view(source, len)).empty();
  } catch (const toml::parse_error &) {
    return false;
  }
}
