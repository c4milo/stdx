//! The sizes of the limiter's table, and the parts of an address that name a network.

/// Bytes of an IPv4 address (RFC 791 §2.3).
pub const ipv4_len = 4;

/// Bytes of an IPv6 address (RFC 4291 §2).
pub const ipv6_len = 16;

/// Bytes of an IPv6 address that name the network of one link: all but the interface identifier
/// (RFC 4291 §2.5.1).
pub const ipv6_network_len = 8;

/// The bytes before an IPv4 address in the IPv6 address that holds it (RFC 4291 §2.5.5.2).
pub const mapped_prefix = "\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\xff\xff";

/// The IPv6 address of the computer itself (RFC 4291 §2.5.3).
pub const ipv6_loopback = "\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x01";

/// The first byte of each IPv4 address of the computer itself (RFC 1122 §3.2.1.3).
pub const ipv4_loopback_first = 127;

/// The first byte of a multicast IPv6 address (RFC 4291 §2.7).
pub const multicast_first = 0xff;

/// The first two bytes of the number of a site. They are those of a multicast address too, so it is
/// the number of no network.
pub const site_first = 0xfffe;

/// The bits of an IPv6 network after the 48 that name its site. One customer gets many networks, and
/// up to all those with one prefix of 48 bits (RFC 6177 §2).
pub const subnet_bits = 16;

/// How many times the stock of a network its IPv6 site has. A site has 65,536 networks, so a limit
/// for each network alone would stop no site.
pub const site_share = 8;

/// The networks that share one set of the table. Each search reads one set, which fills two cache
/// lines.
pub const ways = 8;

/// Bytes of a cache line on the hosts that stdx measures (docs/costs.md). Each set starts on one.
pub const cache_line_len = 64;

/// The longest time that fills a stock, in nanoseconds: 146 years. So no sum of a time and a stock
/// passes 64 bits.
pub const fill_ns_max: u64 = 1 << 62;
