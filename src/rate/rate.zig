//! `stdx.rate`: how often each network may ask a server for something (decision 106).
//!
//! A program makes one `Limiter` for each of its threads, and shares none. It asks `take` before it
//! does work that a stranger can ask for, with the `Network` of the client's address.
//!
//! The module reads no clock and draws no random bytes: the caller passes both (non-negotiable 4).
const rate_limiter = @import("rate_limiter.zig");
const rate_network = @import("rate_network.zig");

pub const Limiter = rate_limiter.Limiter;
pub const Options = rate_limiter.Options;
pub const Network = rate_network.Network;

test {
    _ = rate_limiter;
    _ = rate_network;
    _ = @import("constants.zig");
}
