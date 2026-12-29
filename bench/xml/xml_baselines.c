/* bench-xml's baselines in C (decisions 109 and 111): expat and libxml2. Each call that parses reads one document, and
   returns whether the library took it. */
#include <stdbool.h>
#include <stddef.h>
#include <string.h>

#include <expat.h>
#include <libxml/parser.h>
#include <libxml/xmlwriter.h>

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

/* A `Part` of bench/xml/xml_writer.zig. Each string ends with a zero byte. */
struct part {
  enum { START_ELEMENT, ATTRIBUTE, TEXT, END_ELEMENT } kind;
  const xmlChar *name;
  size_t name_len;
  const xmlChar *value;
  size_t value_len;
};

static int write_part(xmlTextWriterPtr writer, const struct part *part) {
  switch (part->kind) {
    case START_ELEMENT: return xmlTextWriterStartElement(writer, part->name);
    case ATTRIBUTE: return xmlTextWriterWriteAttribute(writer, part->name, part->value);
    case TEXT: return xmlTextWriterWriteString(writer, part->value);
    case END_ELEMENT: return xmlTextWriterEndElement(writer);
  }
  return -1;
}

/* Writes the parts into a buffer of the library, and copies it to `output`. */
size_t bench_libxml2_write(const struct part *parts, size_t count, char *output, size_t capacity) {
  xmlBufferPtr buffer = xmlBufferCreateSize(capacity);
  xmlTextWriterPtr writer = xmlNewTextWriterMemory(buffer, 0);
  bool is_written = writer != NULL;
  for (size_t index = 0; is_written && index < count; ++index) is_written = write_part(writer, &parts[index]) >= 0;
  /* It writes the last bytes into the buffer. */
  xmlFreeTextWriter(writer);
  const size_t len = is_written ? (size_t)xmlBufferLength(buffer) : 0;
  if (len <= capacity) memcpy(output, xmlBufferContent(buffer), len);
  xmlBufferFree(buffer);
  return len <= capacity ? len : 0;
}
