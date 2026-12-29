//! The documents of bench-xml that no package holds (decision 109). Each has the shape of one real
//! format: EC2, S3, OpenStreetMap, Atom or SOAP. A seed draws the values, so each run and each machine reads the
//! same bytes.

const std = @import("std");
const Writer = std.Io.Writer;

/// A generator of the values, so that most elements hold different values.
const Values = struct {
    random: std.Random,

    fn hex(self: Values, writer: *Writer, len: usize) Writer.Error!void {
        for (0..len) |_| try writer.writeByte("0123456789abcdef"[self.random.uintLessThan(u8, 16)]);
    }

    fn number(self: Values, below: u32) u32 {
        return self.random.uintLessThan(u32, below);
    }
};

const Document = struct { name: []const u8, write: *const fn (*Writer, Values) Writer.Error!void };

pub const documents = [_]Document{
    .{ .name = "EC2: 200 instances", .write = write_instances },
    .{ .name = "S3: 1,000 objects", .write = write_objects },
    .{ .name = "a map: attributes alone", .write = write_map },
    .{ .name = "a feed: escaped HTML", .write = write_feed },
    .{ .name = "SOAP: names with a prefix", .write = write_orders },
};

const seed = 1;

pub fn generate(arena: std.mem.Allocator, document: Document) ![]const u8 {
    var generator: std.Random.DefaultPrng = .init(seed);
    var writer: Writer.Allocating = .init(arena);
    try document.write(&writer.writer, .{ .random = generator.random() });
    return writer.written();
}

/// An answer of EC2's DescribeInstances, with a line and its indent for each element.
fn write_instances(writer: *Writer, values: Values) Writer.Error!void {
    try writer.writeAll("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<DescribeInstancesResponse xmlns=\"http://ec2.amazonaws.com/doc/2016-11-15/\">\n    <requestId>");
    try values.hex(writer, 32);
    try writer.writeAll("</requestId>\n    <reservationSet>\n");
    for (0..200) |_| {
        try writer.writeAll("        <item>\n            <reservationId>r-");
        try values.hex(writer, 17);
        try writer.writeAll("</reservationId>\n            <ownerId>111122223333</ownerId>\n            <groupSet/>\n            <instancesSet>\n                <item>\n                    <instanceId>i-");
        try values.hex(writer, 17);
        try writer.writeAll("</instanceId>\n                    <imageId>ami-");
        try values.hex(writer, 17);
        try writer.print(
            \\</imageId>
            \\                    <instanceState>
            \\                        <code>16</code>
            \\                        <name>running</name>
            \\                    </instanceState>
            \\                    <privateDnsName>ip-10-0-{d}-{d}.ec2.internal</privateDnsName>
            \\                    <dnsName/>
            \\                    <reason/>
            \\                    <amiLaunchIndex>0</amiLaunchIndex>
            \\                    <productCodes/>
            \\                    <instanceType>m7g.xlarge</instanceType>
            \\                    <launchTime>2026-11-{d:0>2}T08:{d:0>2}:00.000Z</launchTime>
            \\                    <placement>
            \\                        <availabilityZone>us-east-1a</availabilityZone>
            \\                        <groupName/>
            \\                        <tenancy>default</tenancy>
            \\                    </placement>
            \\                    <monitoring>
            \\                        <state>disabled</state>
            \\                    </monitoring>
            \\                    <tagSet>
            \\                        <item>
            \\                            <key>Name</key>
            \\                            <value>server-{d}</value>
            \\                        </item>
            \\                        <item>
            \\                            <key>aws:autoscaling:groupName</key>
            \\                            <value>servers &amp; workers</value>
            \\                        </item>
            \\                    </tagSet>
            \\                    <ebsOptimized>true</ebsOptimized>
            \\                </item>
            \\            </instancesSet>
            \\        </item>
            \\
        , .{ values.number(256), values.number(256), values.number(28) + 1, values.number(60), values.number(10_000) });
    }
    try writer.writeAll("    </reservationSet>\n</DescribeInstancesResponse>\n");
}

/// An answer of S3's ListObjectsV2, which has no white space between its elements.
fn write_objects(writer: *Writer, values: Values) Writer.Error!void {
    try writer.writeAll("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<ListBucketResult xmlns=\"http://s3.amazonaws.com/doc/2006-03-01/\"><Name>bucket</Name><Prefix></Prefix><KeyCount>1000</KeyCount><MaxKeys>1000</MaxKeys><IsTruncated>false</IsTruncated>");
    for (0..1000) |index| {
        try writer.print("<Contents><Key>logs/2026/11/{d:0>2}/{d:0>6}.json.gz</Key><LastModified>2026-11-{d:0>2}T10:{d:0>2}:00.000Z</LastModified><ETag>&quot;", .{ values.number(28) + 1, index, values.number(28) + 1, values.number(60) });
        try values.hex(writer, 32);
        try writer.print("&quot;</ETag><Size>{d}</Size><StorageClass>STANDARD</StorageClass></Contents>", .{values.number(100_000_000)});
    }
    try writer.writeAll("</ListBucketResult>");
}

/// Points and ways as OpenStreetMap writes them.
fn write_map(writer: *Writer, values: Values) Writer.Error!void {
    try writer.writeAll("<?xml version='1.0' encoding='UTF-8'?>\n<osm version=\"0.6\" generator=\"stdx\">\n");
    for (0..3000) |index| {
        try writer.print("  <node id=\"{d}\" lat=\"51.{d:0>7}\" lon=\"-0.{d:0>7}\" version=\"{d}\" timestamp=\"2026-11-{d:0>2}T12:{d:0>2}:00Z\" changeset=\"{d}\" uid=\"{d}\" user=\"mapper {d}\"/>\n", .{
            index + 100_000_000, values.number(10_000_000), values.number(10_000_000), values.number(9) + 1, values.number(28) + 1, values.number(60), values.number(100_000_000), values.number(1_000_000), values.number(1000),
        });
    }
    for (0..200) |index| {
        try writer.print("  <way id=\"{d}\" visible=\"true\">\n", .{index + 500_000});
        for (0..10) |_| try writer.print("    <nd ref=\"{d}\"/>\n", .{values.number(3000) + 100_000_000});
        try writer.writeAll("    <tag k=\"highway\" v=\"residential\"/>\n    <tag k=\"name\" v=\"Church Street\"/>\n  </way>\n");
    }
    try writer.writeAll("</osm>\n");
}

/// A feed whose entries hold HTML as text, so that each tag of it is two references.
fn write_feed(writer: *Writer, values: Values) Writer.Error!void {
    try writer.writeAll("<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<feed xmlns=\"http://www.w3.org/2005/Atom\" xmlns:media=\"http://search.yahoo.com/mrss/\">\n  <title>A feed</title>\n");
    for (0..200) |index| {
        try writer.print("  <entry>\n    <id>tag:example.com,2026:{d}</id>\n    <title type=\"text\">Entry number {d}</title>\n    <link rel=\"alternate\" type=\"text/html\" href=\"https://example.com/entries/{d}?from=feed&amp;page=1\"/>\n    <media:thumbnail url=\"https://example.com/{d}.jpg\" width=\"72\" height=\"72\"/>\n    <content type=\"html\">", .{ index, index, index, index });
        for (0..5) |_| try writer.print("&lt;p&gt;The {d} servers of the group answered each request that came in the last hour, and no one of them passed its limit of memory. &lt;a href=\"https://example.com/{d}\"&gt;Read more&lt;/a&gt;&lt;/p&gt;\n", .{ values.number(100), values.number(100_000) });
        try writer.writeAll("</content>\n  </entry>\n");
    }
    try writer.writeAll("</feed>\n");
}

/// An answer of a SOAP service, where each name has a prefix.
fn write_orders(writer: *Writer, values: Values) Writer.Error!void {
    try writer.writeAll("<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<soap:Envelope xmlns:soap=\"http://www.w3.org/2003/05/soap-envelope\" xmlns:shop=\"http://example.com/shop\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">\n  <soap:Body>\n    <shop:Orders>\n");
    for (0..1000) |index| {
        try writer.print(
            \\      <shop:Order shop:id="{d}">
            \\        <shop:Customer>customer {d}</shop:Customer>
            \\        <shop:Item shop:count="{d}">product {d}</shop:Item>
            \\        <shop:Total>{d}.{d:0>2}</shop:Total>
            \\        <shop:Note xsi:nil="true"/>
            \\      </shop:Order>
            \\
        , .{ index, values.number(10_000), values.number(9) + 1, values.number(5000), values.number(1000), values.number(100) });
    }
    try writer.writeAll("    </shop:Orders>\n  </soap:Body>\n</soap:Envelope>\n");
}
