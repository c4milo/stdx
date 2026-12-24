/* bench-toml's baselines in C (decision 105): teptris and tomlc17. Each call reads one document into the
 * library's own tree and frees it, and returns whether the library took the document. */
#include <stdbool.h>
#include <stddef.h>

#include <teptris/teptris.h>
#include <tomlc17.h>

bool bench_teptris_parse(const char *source, size_t len);
bool bench_tomlc17_parse(const char *source, size_t len);

bool bench_teptris_parse(const char *source, size_t len) {
  teptris_document *document = NULL;
  bool is_taken = teptris_parse(source, len, NULL, &document) == 0;
  teptris_document_free(document);
  return is_taken;
}

bool bench_tomlc17_parse(const char *source, size_t len) {
  toml_result_t result = toml_parse(source, (int)len);
  bool is_taken = result.ok;
  toml_free(result);
  return is_taken;
}
