// bench-xml's baseline in C++ (decision 109), pugixml. The call reads one document into the library's own tree
// and frees it, and returns whether the library took the document. pugixml does not check the document's UTF-8,
// its characters, its namespaces or that a tag names an attribute once.
#include <cstddef>

#include <pugixml.hpp>

extern "C" bool bench_pugixml_parse(const char *source, std::size_t len) {
  pugi::xml_document document;
  return static_cast<bool>(document.load_buffer(source, len));
}
