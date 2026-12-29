/* bench-xml's baselines in C (decision 109): expat and libxml2. Each call reads one document, and returns
   whether the library took it. */
#include <stdbool.h>
#include <stddef.h>

#include <expat.h>
#include <libxml/parser.h>

static void on_start(void *data, const XML_Char *name, const XML_Char **attributes) {
  (void)name;
  (void)attributes;
  ++*(size_t *)data;
}

static void on_end(void *data, const XML_Char *name) {
  (void)name;
  ++*(size_t *)data;
}

static void on_text(void *data, const XML_Char *text, int len) {
  (void)text;
  *(size_t *)data += (size_t)len;
}

/* The events of the document, with the namespace of each name. */
bool bench_expat_parse(const char *source, size_t len) {
  size_t count = 0;
  XML_Parser parser = XML_ParserCreateNS(NULL, '|');
  if (parser == NULL) return false;
  XML_SetUserData(parser, &count);
  XML_SetElementHandler(parser, on_start, on_end);
  XML_SetCharacterDataHandler(parser, on_text);
  const bool is_taken = XML_Parse(parser, source, (int)len, XML_TRUE) == XML_STATUS_OK;
  XML_ParserFree(parser);
  return is_taken && count > 0;
}

/* The library's own tree, with the document's entities replaced. */
bool bench_libxml2_parse(const char *source, size_t len) {
  xmlDocPtr document = xmlReadMemory(source, (int)len, NULL, NULL, XML_PARSE_NOENT | XML_PARSE_NONET | XML_PARSE_NOERROR | XML_PARSE_COMPACT);
  const bool is_taken = document != NULL;
  xmlFreeDoc(document);
  return is_taken;
}
