//! Elements, attributes, text and the other content (XML §2, §3).

const log = @import("../event_log_test.zig");
const expect = log.expect;
const refused = log.expect_refused;

test "elements, and the two shapes of an empty one" {
    try expect("<a/>", "(a a)");
    try expect("<a></a>", "(a a)");
    try expect("<a ></a >", "(a a)");
    try expect("<a\n/>\n", "(a a)");
    try expect("<a><b><c/></b><b/></a>", "(a (b (c c) b) (b b) a)");
}

test "names of each length and of other scripts" {
    try expect("<a.b-c_1></a.b-c_1>", "(a.b-c_1 a.b-c_1)");
    try expect("<abcdefghijklmno/>", "(abcdefghijklmno abcdefghijklmno)");
    try expect("<abcdefghijklmnop/>", "(abcdefghijklmnop abcdefghijklmnop)");
    try expect("<abcdefghijklmnopq></abcdefghijklmnopq>", "(abcdefghijklmnopq abcdefghijklmnopq)");
    try expect("<_/>", "(_ _)");
    try expect("<übergröße ß='1'/>", "(übergröße ß=\"1\" übergröße)");
    try expect("<日本語><名/></日本語>", "(日本語 (名 名) 日本語)");
    try expect("<a\u{10000}/>", "(a\u{10000} a\u{10000})");
    try expect("<a·/>", "(a· a·)");
    try refused("<·a/>", error.InvalidName, 1);
    try refused("<1a/>", error.InvalidName, 1);
    try refused("<-a/>", error.InvalidName, 1);
    try refused("<a×/>", error.InvalidTag, 2);
}

test "an end tag names its element" {
    try refused("<a></b>", error.MismatchedEndTag, 5);
    try refused("<a></ab>", error.MismatchedEndTag, 5);
    try refused("<ab></a>", error.MismatchedEndTag, 6);
    try refused("<abcdefghijklmnopq></abcdefghijklmnopr>", error.MismatchedEndTag, 21);
    try refused("<a></a b>", error.InvalidTag, 7);
    try refused("<a></ a>", error.InvalidName, 5);
    try refused("<a><b></a></b>", error.MismatchedEndTag, 8);
}

test "attributes keep their order and their values" {
    try expect("<a b='1' c=\"2\"/>", "(a b=\"1\" c=\"2\" a)");
    try expect("<a  b = '1'\n\tc\n=\n\"2\" ></a>", "(a b=\"1\" c=\"2\" a)");
    try expect("<a b='\"' c=\"'\"/>", "(a b=\"\"\" c=\"'\" a)");
    try expect("<a b='' c='>'/>", "(a b=\"\" c=\">\" a)");
    try expect("<a abcdefghijklmnopqrs='0123456789abcdefghij'/>", "(a abcdefghijklmnopqrs=\"0123456789abcdefghij\" a)");
    try expect("<a b=\"0123456789abcdefghij0123456789abcdefghij\" cd=\"2\"/>", "(a b=\"0123456789abcdefghij0123456789abcdefghij\" cd=\"2\" a)");
}

test "a value has its references replaced and its white space as spaces" {
    try expect("<a b='&lt;&gt;&amp;&quot;&apos;'/>", "(a b=\"<>&\"'\" a)");
    try expect("<a b='x&#65;&#x42;&#x20AC;'/>", "(a b=\"xAB€\" a)");
    try expect("<a b='1\t2\n3\r\n4\r5'/>", "(a b=\"1 2 3 4 5\" a)");
    try expect("<a b='&#9;&#10;&#13;'/>", "(a b=\"\t\n\r\" a)");
    try expect("<a b='&amp;' c='&lt;' d='plain'/>", "(a b=\"&\" c=\"<\" d=\"plain\" a)");
}

test "a tag that is wrong" {
    try refused("<a b/>", error.InvalidTag, 4);
    try refused("<a b=/>", error.InvalidTag, 5);
    try refused("<a b=1/>", error.InvalidTag, 5);
    try refused("<a b='1'c='2'/>", error.InvalidTag, 8);
    try refused("<a b=\"1\"c=\"2\"/>", error.InvalidTag, 8);
    try refused("<a / >", error.InvalidTag, 3);
    try refused("<a/b>", error.InvalidTag, 2);
    try refused("<a b='<'/>", error.LessThanInAttribute, 6);
    try refused("<a b=\"x<\"/>", error.LessThanInAttribute, 7);
    try refused("<a b='&'/>", error.InvalidReference, 6);
    try refused("<a b='1' b='2'/>", error.DuplicateAttribute, 9);
    try refused("<a b=\"1\" c=\"3\" b=\"2\"/>", error.DuplicateAttribute, 15);
    try refused("<a =\"1\"/>", error.InvalidName, 3);
}

test "a long tag that names an attribute twice" {
    try refused("<a bc=\"1\" bc=\"2\" d=\"a value of a block and more\"/>", error.DuplicateAttribute, 10);
    // These two names have the same hash, and are two attributes.
    try expect("<a be=\"1\" bccg=\"2\" d=\"a value of a block and more\"/>", "(a be=\"1\" bccg=\"2\" d=\"a value of a block and more\" a)");
}

test "text and references to characters" {
    try expect("<a>one &lt; two &#x263A;</a>", "(a \"one < two ☺\" a)");
    try expect("<a>&quot;&apos;&gt;&amp;</a>", "(a \"\"'>&\" a)");
    try expect("<a>&#x10FFFF;&#1114111;</a>", "(a \"\u{10FFFF}\u{10FFFF}\" a)");
    try expect("<a>&#000000000000000000000065;</a>", "(a \"A\" a)");
    try expect("<a>a text longer than one block, ünd with ☺ in it</a>", "(a \"a text longer than one block, ünd with ☺ in it\" a)");
    try refused("<a>&#xD800;</a>", error.InvalidCharacterReference, 3);
    try refused("<a>&#0;</a>", error.InvalidCharacterReference, 3);
    try refused("<a>&#1;</a>", error.InvalidCharacterReference, 3);
    try refused("<a>&#xFFFE;</a>", error.InvalidCharacterReference, 3);
    try refused("<a>&#x110000;</a>", error.InvalidCharacterReference, 3);
    try refused("<a>&#99999999999999999999;</a>", error.InvalidCharacterReference, 3);
    // 65 and 2 to the 32, which 32 bits would hold as 65.
    try refused("<a>&#x100000041;</a>", error.InvalidCharacterReference, 3);
    try refused("<a>&#;</a>", error.InvalidReference, 3);
    try refused("<a>&#x;</a>", error.InvalidReference, 3);
    try refused("<a>&#xG;</a>", error.InvalidReference, 3);
    try refused("<a>&#A;</a>", error.InvalidReference, 3);
    try refused("<a>&lt</a>", error.InvalidReference, 3);
    try refused("<a>& </a>", error.InvalidReference, 3);
    try refused("<a>&unknown;</a>", error.UndeclaredEntity, 3);
}

test "each line end is one line feed" {
    try expect("<a>1\r\n2\r3\n4\r\r\n5</a>", "(a \"1\n2\n3\n4\n\n5\" a)");
    try expect("<a>\r\n</a>", "(a \"\n\" a)");
    try expect("<a>\r</a>", "(a \"\n\" a)");
    try expect("<a>x&#13;\r\n</a>", "(a \"x\r\n\" a)");
    try expect("<a><!--1\r\n2\r3--><?p 1\r\n2\r3?><![CDATA[1\r\n2\r3]]></a>", "(a --1\n2\n3-- ?p[1\n2\n3] \"1\n2\n3\" a)");
}

test "brackets in text" {
    try expect("<a>]]</a>", "(a \"]]\" a)");
    try expect("<a>x]>]] ></a>", "(a \"x]>]] >\" a)");
    try expect("<a>]]&gt;</a>", "(a \"]]>\" a)");
    try refused("<a>]]></a>", error.MisplacedCdataEnd, 3);
    try refused("<a>text]]></a>", error.MisplacedCdataEnd, 7);
    try refused("<a>]]]></a>", error.MisplacedCdataEnd, 4);
}

test "a CDATA section is text" {
    try expect("<a>x<![CDATA[<b>&amp;]]]]>y</a>", "(a \"x<b>&amp;]]y\" a)");
    try expect("<a><![CDATA[]]></a>", "(a a)");
    try expect("<a><![CDATA[]]]></a>", "(a \"]\" a)");
    try refused("<a><![CDATA[x</a>", error.Truncated, 17);
    try refused("<a><![cdata[x]]></a>", error.InvalidMarkup, 3);
    try refused("<a><!ELEMENT b ANY></a>", error.InvalidMarkup, 3);
}

test "comments and processing instructions" {
    try expect("<a><!----><!-- b - c --></a>", "(a ---- -- b - c -- a)");
    try expect("<a><?p?><?p  x ? y?><?xmlx?></a>", "(a ?p[] ?p[x ? y] ?xmlx[] a)");
    try expect("<?p 1?><!--2--><a/><!--3--><?p 4?>", "?p[1] --2-- (a a) --3-- ?p[4]");
    try refused("<a><!-- -- --></a>", error.InvalidComment, 8);
    try refused("<a><!-- ---></a>", error.InvalidComment, 8);
    try refused("<a><?xml x?></a>", error.ReservedTarget, 5);
    try refused("<a><?XmL?></a>", error.ReservedTarget, 5);
    try refused("<a><??></a>", error.InvalidName, 5);
    try refused("<a><?p+?></a>", error.InvalidName, 6);
}

test "a document is one root element" {
    try refused("", error.Truncated, 0);
    try refused(" ", error.Truncated, 1);
    try refused("<!-- -->", error.Truncated, 8);
    try refused("<a>", error.Truncated, 3);
    try refused("<a>text", error.Truncated, 7);
    try refused("<a", error.Truncated, 2);
    try refused("<a b='1", error.Truncated, 7);
    try refused("<a></a", error.Truncated, 6);
    try refused("<a/><b/>", error.ContentOutsideRoot, 4);
    try refused("<a/>x", error.ContentOutsideRoot, 4);
    try refused("x<a/>", error.ContentOutsideRoot, 0);
    try refused("<a/>&amp;", error.ContentOutsideRoot, 4);
    try refused("<a/><![CDATA[]]>", error.ContentOutsideRoot, 4);
    try refused("<a/></a>", error.ContentOutsideRoot, 4);
}
