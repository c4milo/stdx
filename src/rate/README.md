# stdx.rate

`stdx.rate` limits how often each network may ask a server for something
([decision 106](../../docs/decisions.md)). It needs no heap, no lock and no clock, and its table has a
fixed size.

Use it before work that a stranger can ask for: a sign-in, an email, or a guess at a code.

## Use

```zig
/// A network may start 600 sign-ins at once, and then 2 more in each second.
const SignInLimiter = stdx.rate.Limiter(.{ .permits_max = 600, .permit_ns = std.time.ns_per_s / 2 });

/// Whether the client at `address` may start a sign-in. `address` has 4 bytes for IPv4, or 16 for IPv6.
fn may_sign_in(limiter: *SignInLimiter, address: []const u8, now_ns: u64) bool {
    const network: stdx.rate.Network = .of(address);
    return network == .loopback or limiter.take(network, 1, now_ns);
}
```

A program calls `init` once, with 8 random bytes as a number, and makes one limiter for each thread.
`take` gives false when the stock of the network is too small, and then it takes nothing. A request
that costs more can take more permits.

An HTTP server answers a refused request with the status 429
([RFC 6585 §4](https://www.rfc-editor.org/rfc/rfc6585#section-4)).

## What a network is

| Address | Counted as | Its stock |
|---|---|---|
| IPv4 | The whole address | `permits_max` |
| IPv6 | The first 64 bits, because one computer has all the addresses behind them | `permits_max` |
| IPv6 | The first 48 bits too, because one customer often has all the networks behind them | 8 times `permits_max` |

An IPv4 address inside an IPv6 one, as a socket for both gives it, counts as IPv4.

## Limit connections in the firewall too

A new connection costs a server much more than a refused request, because of the keys of TLS. This
module sees a client only after that. The rules of nftables in [`connections.nft`](connections.nft)
make the kernel of Linux drop the connections of one address that opens too many:

```bash
nft --define port=443 --file connections.nft
```

The two limits do different work. The kernel counts connections, and cannot see what a request
inside TLS asks for. The server knows that, and can tell the person to wait.

## Limits

- Many people can share one IPv4 address, such as an office. Give them a stock that is large enough.
- A flood from many networks passes, because each one has a stock.
- A full table forgets the networks that asked least. `networks_max` is 8,192, which takes 128 KiB.
- The counts are gone after a restart, and each thread has its own.
- Behind a proxy, all clients have the address of the proxy. Then the proxy must limit them.
- `now_ns` comes from a clock that never goes back. A clock that does makes networks wait longer.
