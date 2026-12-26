# stdx.rate_limit

`stdx.rate_limit` limits how often each network may ask a server for something
([decision 106](../../docs/decisions.md)). It needs no heap, no lock and no clock, and its table has a
fixed size.

Use it before work that a stranger can ask for: a sign-in, an email, or a guess at a code.

## Use

```zig
/// A network may start 600 sign-ins at once, and then 2 more in each second.
const SignInLimit = stdx.rate_limit.PerNetwork(.{ .permits_max = 600, .permit_ns = std.time.ns_per_s / 2 });

/// Whether the client at `address` may start a sign-in. `address` has 4 bytes for IPv4, or 16 for IPv6.
fn may_sign_in(limiter: *SignInLimit, address: []const u8, now_ns: u64) bool {
    const network: stdx.rate_limit.Network = .of(address);
    return network == .loopback or limiter.take(network, 1, now_ns);
}
```

A program calls `init` once and makes one limiter for each thread. `init` takes 8 random bytes as a
number, which must stay secret. Who knows it can pick networks that push each other out of the table.

`take` gives false when the stock of the network is too small, and then it takes nothing. A request
that costs more can take more permits, up to `permits_max`. More than that stops the program, so bound
a cost that comes from what a client sent.

An HTTP server answers a refused request with the status 429
([RFC 6585 §4](https://www.rfc-editor.org/rfc/rfc6585#section-4)).

## What a network is

| Address | Counted as | Its stock |
|---|---|---|
| IPv4 | The whole address | `permits_max` |
| IPv6 | The first 64 bits, because one computer has all the addresses behind them | `permits_max` |
| IPv6 | The first 48 bits too, because one customer can have all the networks behind them | 8 times `permits_max` |

An IPv4 address inside an IPv6 one, as a socket for both gives it, counts as IPv4.

## Limit connections in the firewall too

A new connection costs a server much more than a refused request, because of the keys of TLS. This
module sees a client only after that. The rules of nftables in [`connections.nft`](connections.nft)
make the kernel of Linux refuse the connections of an address that opens or holds too many:

```bash
nft --define port=443 --file connections.nft
```

Each IPv4 address, and each IPv6 network of 64 bits, holds 64 connections. An IPv6 site of
48 bits holds 128. The file states its other numbers and what it does not do. The two limits do
different work. The kernel counts connections, and cannot see what a request inside TLS asks for. The
server knows that, and can tell the person to wait.

## Limits

- Many people can share one IPv4 address, such as an office. Give them a stock that is large enough. The
  64 connections of the firewall count for them together too.
- Some providers give each home or phone a part of one IPv6 site. Eight of them can use up its stock,
  and two can hold its 128 connections. Then the others wait too.
- An IPv6 server behind a NAT64 translator sees all IPv4 clients as one network.
- A flood from many networks passes, because each one has a stock.
- A full table forgets the networks that asked least. `networks_max` is 8,192, which takes 128 KiB.
- The counts are gone after a restart, and each thread has its own.
- Behind a proxy, all clients have the address of the proxy. Then the proxy must limit them.
- `now_ns` comes from a clock that never goes back. A clock that does makes networks wait longer. A client whose address nobody knows has no network.
