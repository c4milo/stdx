# stdx.crypto

`stdx.crypto` is [chapulin](https://github.com/c4milo/chapulin)'s cryptography: TLS 1.3 over TCP
and under QUIC, JSON Web Signatures, DNSSEC, SCRAM's calls, the hashes, HMAC and HKDF of
chapulin's key schedule, encryption for stored data and for file formats, the X-Wing key encapsulation
mechanism, and P-256 keys with the requests for their certificates. stdx writes no cryptography of its own ([decision 87](../../docs/decisions.md)). chapulin holds every cipher, signature, hash and
MAC, and its proofs and constant-time checks cover them.

## Use

A dependent asks for the module in its `build.zig`, with `.crypto = true`:

```zig
const stdx_crypto = b.dependency("stdx", .{ .target = target, .release = true, .crypto = true });
crypto_exe.root_module.addImport("stdx", stdx_crypto.module("stdx"));
```

Without the option, stdx fetches no chapulin and compiles no C, and `stdx.crypto` names the option
in a compile error.

A program makes one value when it starts, with `init`, and passes it to each call that runs
chapulin's code. The value holds the CPU features the program detected once, which its codecs take
too, and a cryptographically secure random source. `std.Random` is an interface over any
generator, so stdx cannot check the source: `std.Random.DefaultPrng` is not cryptographic, and a
`std.Random.DefaultCsprng` that two threads share races on its state. A program wraps
`io.randomSecure`, which is thread-safe, keeps no state that a fork copies, and has no weaker
fallback:

```zig
/// A random source over the operating system's entropy. Each draw calls `io.randomSecure`, which
/// is thread-safe, keeps no state that a fork copies, and has no weaker fallback. A draw that fails
/// halts the program, so no session runs on bytes the system did not give.
const SecureRandom = struct {
    io: std.Io,

    fn fill(pointer: *anyopaque, bytes: []u8) void {
        const self: *SecureRandom = @ptrCast(@alignCast(pointer));
        self.io.randomSecure(bytes) catch |err| std.debug.panic("no entropy: {t}", .{err});
    }

    fn random(self: *SecureRandom) std.Random {
        return .{ .ptr = self, .fillFn = fill };
    }
};
```

```zig
// The random source of every session and signature: the operating system's entropy.
var secure: SecureRandom = .{ .io = init.io };
// The CPU features the program detects once, for its codecs and for stdx.crypto alike.
const features = stdx.platform.CpuFeatures.detect();
// PSTATE.DIT on this thread, where the core has FEAT_DIT. Elsewhere the call changes nothing.
_ = stdx.platform.set_data_independent_timing(features, true);
const crypto = stdx.crypto.init(features, secure.random());
```

Each draw is a system call. stdx makes none itself (non-negotiable 1), so the program owns them.
It is a value and not a global, so no call runs before it exists, and no two threads race to set
it. A program calls chapulin's hashes through it, signs with `crypto.jws.sign(&out, key, input)`, and
checks a signature with `crypto.jws.verify(&options)`:

```zig
var digest: [stdx.crypto.hash.sha256_len]u8 = undefined;
try crypto.hash.sha256(&digest, "abc");
```

A program passes the value where a call starts something: a session's `init`, a hash stream's
`stdx.crypto.hash.Sha256.init(crypto)`, a DNSSEC hash's `stdx.crypto.dnssec.Hash.init(crypto, ...)`,
a key reader's `tls.init_from_pem(crypto, ...)` and a Retry token's `quic.token_mint(crypto, ...)`,
as it passes an allocator.

A program that needs a certificate makes a key and a PKCS #10 request for it. Both draw from the
value's random source:

```zig
// A new P-256 key, and the request that an authority takes, in DER.
var key: certificate_request.Key = .{};
defer key.wipe();
try crypto.certificate_request.generate_key(&key);
const names = [_][]const u8{ "example.com", "*.example.com" };
var der: [certificate_request.request_len_max(24, 2)]u8 = undefined;
const request = try crypto.certificate_request.write(&der, &.{ .private_key = &key.private_key, .names = &names });
```

A program can also be the authority, for servers that only its own clients reach. It signs the certificate
that answers a request, and each client trusts the authority's certificate alone:

```zig
// The program decides that the requester may have this name: the request proves only that the
// requester holds the key. The certificate is valid for one day.
const name = "db.example.com";
var certificate_der: [certificate_request.certificate_len_max(certificate_request.authority_len_max, name.len)]u8 = undefined;
const certificate = try crypto.certificate_request.sign_certificate(&certificate_der, &.{
    .request = request,
    .authority = authority.certificate,
    .authority_private_key = authority.private_key,
    .name = name,
    .not_before = now,
    .not_after = now + 24 * 60 * 60,
});
// The certificate's PEM file, which most servers read.
var certificate_file: [certificate_request.certificate_pem_len(certificate_der.len)]u8 = undefined;
const certificate_pem = try certificate_request.certificate_to_pem(&certificate_file, certificate);
```

The authority's certificate needs a P-256 key, a subject, a subjectKeyIdentifier, a critical basicConstraints
with CA:TRUE, and a keyUsage with keyCertSign. If it has an extendedKeyUsage, that must list the purpose of the
new certificate: serverAuth or clientAuth. It must have no nameConstraints and no other critical extension.
`sign_certificate` refuses any other authority.

A program can also make its authority. A root signs its own certificate, and its key can stay on a server
that signs rarely. An intermediate is an authority that a root signs, for a shorter time. If the key of an
intermediate leaks, the root signs a certificate for a new key, and each client keeps its root. The old
certificate stays valid until its `not_after`, because stdx writes no revocation list. So give an
intermediate a short validity period:

```zig
// The root, valid for one year. Its certificate is what each client trusts.
var root_key: certificate_request.Key = .{};
defer root_key.wipe();
try crypto.certificate_request.generate_key(&root_key);
var root_der: [certificate_request.root_len_max]u8 = undefined;
const root = try crypto.certificate_request.sign_root(&root_der, &.{
    .private_key = &root_key.private_key,
    .name = "Example root",
    .not_before = now,
    .not_after = now + 365 * 24 * 60 * 60,
});
// The intermediate, valid for 30 days. `intermediate_request` is the request of the server that
// holds its key.
var intermediate_der: [certificate_request.intermediate_len_max(root_der.len)]u8 = undefined;
const intermediate = try crypto.certificate_request.sign_intermediate(&intermediate_der, &.{
    .request = intermediate_request,
    .root = root,
    .root_private_key = &root_key.private_key,
    .name = "Example intermediate",
    .not_before = now,
    .not_after = now + 30 * 24 * 60 * 60,
});
```

To sign with the intermediate, pass its certificate as `.authority` and its key as `.authority_private_key`.
Each server and client presents its own certificate, and then the intermediate's. The intermediate needs a
name that differs from the root's, and it cannot end after the root. The program decides which requester
becomes an intermediate.

In mutual TLS, the server also checks a certificate of each client. To sign one, the authority sets
`.purpose = .client`. The server sets `client_auth = .required`, and `client_anchors` to the authority's
certificate. With an intermediate, that is the root's certificate. The server then refuses a client that
presents a server's certificate.

A program that stores a secret encrypts it first, with `cose`. COSE ([RFC 9052](https://www.rfc-editor.org/rfc/rfc9052))
is the IETF's format for encrypted data. A changed secret does not open. The `aad` binds the secret to
its name, so it does not open in another place:

```zig
// The key that seals, from 32 random bytes that the program keeps away from what it stores.
var storage_key = crypto.cose.key_from(&program_key);
defer storage_key.wipe();
// The key's PEM file, encrypted. The program stores `sealed` as it is.
var file: [certificate_request.key_pem_len]u8 = undefined;
defer std.crypto.secureZero(u8, &file);
try crypto.certificate_request.key_to_pem(&key.private_key, &file);
var buffer: [cose.sealed_len(file.len)]u8 = undefined;
const sealed = try crypto.cose.seal(&buffer, &.{ .key = &storage_key, .aad = "example.com", .secret = &file });
// The same file, back in clear. An error when any byte of `sealed` changed.
_ = try crypto.cose.open(&file, &.{ .keys = &.{&storage_key}, .aad = "example.com", .sealed = sealed });
```

Each secret gets a key of its own, which `seal` derives from the program's key and a new random salt
(direct+HKDF-SHA-256). ChaCha20-Poly1305 encrypts the secret with it. Another COSE library that has the
two algorithms opens the sealed bytes with the same key. They take 91 bytes more than the secret, or
less.

The sealed bytes name their key, so a program can change its key, and what it stored before still opens:

1. The program passes both keys to `open`.
2. It seals again each secret for which `new_key.is_named_by(sealed)` is false.
3. It opens each secret with the new key alone, and then deletes the old key.

This order does not help after somebody else read the old key: that person could write secrets of their own
until step 3. The `aad` has limits too. Two places need two different `aad`s, so put a separator
between the parts of a name. An older sealed secret of the same place still opens there.

A secret has 65,519 bytes or fewer, and an `aad` 1,024 or fewer. `open` reads the form that `seal` writes
alone, which `src/crypto/crypto_cose.zig` states. It refuses a message whose parts another library wrote in
another order.

A program that encrypts a file for the holder of a key makes a shared secret with `xwing`. X-Wing is
made to resist a quantum computer. The writer needs the reader's public key alone:

```zig
// The reader keeps `reader_key`, and gives `reader_public` to whoever writes the file.
var reader_key: [xwing.decapsulation_key_len]u8 = undefined;
defer std.crypto.secureZero(u8, &reader_key);
var reader_public: [xwing.encapsulation_key_len]u8 = undefined;
crypto.xwing.generate_key(&reader_key, &reader_public);

// The writer makes a shared secret, and stores the ciphertext that gives it to the reader.
var ciphertext: [xwing.ciphertext_len]u8 = undefined;
var shared_secret: [xwing.shared_secret_len]u8 = undefined;
defer std.crypto.secureZero(u8, &shared_secret);
try crypto.xwing.encapsulate(&ciphertext, &shared_secret, &reader_public);

// The reader gets the same secret from the ciphertext.
var opened_secret: [xwing.shared_secret_len]u8 = undefined;
defer std.crypto.secureZero(u8, &opened_secret);
try crypto.xwing.decapsulate(&opened_secret, &ciphertext, &reader_key);
```

Derive a key from the secret with `crypto.hash.hkdf_expand`, and encrypt the file with `xchacha20`. For
several readers, encrypt the file once under a random key, and encrypt that key for each reader under the
key from their secret. Take `aes256_gcm` or `chacha20_poly1305` only when a file format names it.

`decapsulate` refuses few changed ciphertexts. For the others it gives another secret and no error, and the
cipher then refuses the file. X-Wing does not tell the reader who wrote the file.

`init` computes chapulin's descriptions of the CPU once, so a call of `hash` does no mapping:
a hash of "abc" spends 22 instructions outside chapulin's own code, where stdx spent 57 when it mapped
the features at each call (design §8 step 33). Each other call maps them again, about 38 instructions.

The sessions and their options are stdx's. `tls.ClientOptions` and `tls.ServerOptions` hold every
field of chapulin's options but `cpu` and `random`, which stdx fills from the value. A session
starts with that value and stdx's options, and no program names chapulin's description of the CPU:

- `client.init(crypto, &options, handshake_buf)` for a `tls.Client(limits)`, and
  `server.init(crypto, &options, sni_buf, handshake_buf)` for a `tls.Server`. The handshake alone
  uses `handshake_buf`. The session wipes it and gives it back when it connects, fails or closes,
  so a server lends one buffer to one handshake at a time.
- `client.init(crypto, &options, transport_params, peer_params)` for a `quic.Client`, and the
  server's with `sni_buf` last.
- `options.check(crypto)` checks a server's keys before a session takes them.

Every other call of a session is chapulin's, which stdx's session forwards. A TCP session holds no
receive buffer and no send callback, as chapulin 0.11.0 gives it:

- `read(input, reply)` opens one record where it lies in `input`, and returns its plaintext as a
  slice of `input`. The caller drops the `consumed` bytes and calls again until `consumed` is 0.
- `seal(buf, pt_len, side_buf)` seals the plaintext that the caller wrote at
  `buf[tls.plaintext_offset..]`, and returns the records as a slice at the front of `buf`. A
  KeyUpdate goes into `side_buf`, and the caller sends it before the records.
- `seal_len_max(cap)` answers the most plaintext one `seal` takes when its records and the KeyUpdate
  in `side_buf` share `cap` bytes, as when the caller sends both from one buffer. It counts the
  KeyUpdate only for a seal that writes one. The caller asks after its reads, right before the
  seal (chapulin's decision 253, in 0.12.0).
- `end`, `fail` and `input_end` write their alert into the caller's buffer. A program calls
  `input_end` once, when its transport's input ends.
- A connected session refuses each of these calls at an address other than the one its `init`
  got (chapulin's decision 251). So a program does not copy or move a session after `init`.

`tls.init_from_pem` reads a PEM key, and `jws.sign` draws its noise from the value's random source.

stdx maps the features to chapulin's description of the CPU, so a program names no type of
chapulin's. Each call states whether the calling thread runs AES, the carry-less multiply and the
widening multiply in data-independent time:

- arm64: when the features hold FEAT_DIT and the thread's PSTATE.DIT is 1. stdx reads the mode
  at each call with `stdx.platform.data_independent_timing`, one instruction. A program sets it with
  `stdx.platform.set_data_independent_timing`, on each thread that runs chapulin's code
  ([`stdx.platform`](../platform/README.md)).
- x86-64: always, as Go and BoringSSL state it. No program can read DOITM, the mode's bit on
  x86-64.
- Any other architecture: never.

Under the statement, chapulin runs AES-GCM and the widening multiplies on the instructions the
features hold. Without it, chapulin runs TLS_CHACHA20_POLY1305_SHA256 and its code that needs no
such mode. On arm64 under the statement, SHA-256, SHA-512 and SHA-3 run on the instructions the
features hold, except SHA-3 on an Arm Neoverse N2, which `CpuFeatures.midr` names. That core runs
Keccak faster in its general registers, and AES-GCM keeps the SHA-3 extension's EOR3 there. On
x86-64, SHA-384 and SHA-512 run on AVX2 where the features hold it, and SHA-3 on BMI1 and BMI2.
Every other hash runs chapulin's portable code.

On x86-64, chapulin also runs each kernel whose instructions the features hold:

- `avx512` with `vaes`: AES-GCM on the 512-bit registers, and the four-way Keccak of ML-KEM and
  ML-DSA-87 on AVX-512 VL.
- `avx512_ifma`: ChaCha20, Poly1305 and RSA on the 512-bit registers.
- `bmi2` with `adx`: X25519, P-256 and RSA signing on MULX, ADCX and ADOX.
- `bmi1` with those two: SHA-3 and SHAKE on ANDN and RORX.

A program that does not want a kernel clears its feature in the value that it passes to `init`.
On some Intel CPUs the first record after a quiet period takes longer on the 512-bit registers
([decision 87](../../docs/decisions.md) as amended a fifteenth time).

stdx is the one place that asks chapulin for its module. So a program that names chapulin only
through stdx links one chapulin, which chapulin requires.

## What it holds

The module names chapulin's Zig module of `TRANSPORT=nonblocking`. chapulin compiles its two
objects apart, so each has its own types, and each gets one flat namespace here. chapulin's
[docs/zig.md](https://github.com/c4milo/chapulin/blob/main/docs/zig.md) describes each name, under
the object it comes from.

| Name | What it is | chapulin's name |
| --- | --- | --- |
| `tls` | TLS 1.3 over TCP: `tls.Client` and `tls.Server`, stdx's sessions over chapulin's, and stdx's options, the readers of PEM keys, chains, anchors and CRLs, the readers of a certificate's fields in `tls.x509`, and the values a session negotiates. Each session's `init`, `ServerOptions.check` and `init_from_pem` take the `Context` | `tcp`, with its sessions in `tcp.tcp` |
| `quic` | TLS 1.3 under QUIC: `quic.Client` and `quic.Server`, stdx's sessions over chapulin's, the handshake and packet protection a QUIC stack drives, and the QUIC object's own options and keys, which take the `Context` as `tls`'s do | `quic`, with its sessions in `quic.quic` |
| `jws` | JSON Web Signatures: RS256, ES256 and EdDSA, and base64url ([RFC 7515](https://www.rfc-editor.org/rfc/rfc7515)). The value's field `jws` checks and signs, as `crypto.jws.verify` and `crypto.jws.sign` | `tcp.jws` |
| `dnssec` | The check of an RRSIG, and the digests of NSEC3 and DS records ([RFC 4034](https://www.rfc-editor.org/rfc/rfc4034)). The value's field `dnssec` checks, as `crypto.dnssec.verify`, and a hash's `init` takes the value | `tcp.dnssec` |
| `scram` | PBKDF2, a compare in constant time, base 64, and RFC 5929's tls-server-end-point ([RFC 7677](https://www.rfc-editor.org/rfc/rfc7677)). SCRAM's H() and HMAC() are `hash`'s. The value's field `scram` calls them, as `crypto.scram.pbkdf2_hmac_sha256` | `tcp.scram` |
| `hash` | SHA-256, SHA-384, SHA-512 and SHA-512/256 as a stream and over a whole input, SHA3-256 and SHA3-512, SHAKE128 and SHAKE256, HMAC over the three SHA-2 hashes, and HKDF's Extract and Expand ([RFC 5869](https://www.rfc-editor.org/rfc/rfc5869)). The value's field `hash` calls them, as `crypto.hash.sha256`, and a stream's `init` takes the value | `tcp.hash` |
| `xchacha20` | XChaCha20-Poly1305 for data a program stores ([draft-irtf-cfrg-xchacha](https://datatracker.ietf.org/doc/html/draft-irtf-cfrg-xchacha-03)). The value's field `xchacha20` seals, under a nonce that it draws, and opens | `tcp.xchacha20` |
| `cose` | Each secret a program stores, encrypted in COSE ([RFC 9052](https://www.rfc-editor.org/rfc/rfc9052), [RFC 9053](https://www.rfc-editor.org/rfc/rfc9053)): ChaCha20-Poly1305 under a new key for each secret. The value's field `cose` makes the key, seals and opens | `tcp.chacha20_poly1305`, and `hash` |
| `xwing` | X-Wing, a post-quantum key encapsulation mechanism of ML-KEM-768 and X25519 ([draft-connolly-cfrg-xwing-kem](https://datatracker.ietf.org/doc/html/draft-connolly-cfrg-xwing-kem-10)). The value's field `xwing` makes a key pair, and encapsulates and decapsulates a shared secret | `tcp.xwing` |
| `aes256_gcm` | AES-256-GCM under a nonce of 32 bytes, for a file format that names it ([SP 800-38D](https://csrc.nist.gov/pubs/sp/800/38/d/final)). The value's field `aes256_gcm` seals, under a nonce that it draws, and opens | `tcp.aes256_gcm` |
| `chacha20_poly1305` | ChaCha20-Poly1305 under a nonce that the program gives, for a format that states how to make each nonce ([RFC 8439](https://www.rfc-editor.org/rfc/rfc8439)). The value's field `chacha20_poly1305` seals and opens | `tcp.chacha20_poly1305` |
| `certificate_request` | A new P-256 key, its PEM file, and a request for its certificate ([RFC 2986](https://www.rfc-editor.org/rfc/rfc2986)). For a private authority, the certificate, for a server or a client, that answers a request, and its PEM file ([RFC 5280](https://www.rfc-editor.org/rfc/rfc5280), [RFC 7468](https://www.rfc-editor.org/rfc/rfc7468)). The value's field `certificate_request` calls them | `tcp.certificate_request` |
| `init` and `Context` | The value a program makes once from its CPU features, [`stdx.platform.CpuFeatures`](../platform/README.md), and its random source | none: stdx's own |

A QUIC session takes the QUIC object's types: `quic.ClientOptions`, never `tls.ClientOptions`.

## Options

- `crypto`: fetch chapulin and give `stdx.crypto`. Off for a dependent, on in stdx's own build.
- `crypto_keylog`: build chapulin with `KEYLOG=on`, so each session hands its traffic secrets to
  `ch_keylog`, which the program defines. It is for a program's tests that read a capture, never
  for a program that ships.
  Zig gives each file to one module of a compile, so one image holds one stdx. A test image over
  the stdx of `crypto_keylog` builds its own copy of each module of the program that imports stdx.

## Limits

- chapulin builds `jws`, `dnssec`, `scram`, `hash`, `xchacha20`, `xwing`, `aes256_gcm`,
  `chacha20_poly1305` and `certificate_request` for an arm64 target with NEON or an x86-64 target with
  SSE2 alone. On any other target each names that in a compile error, and TLS runs
  TLS_CHACHA20_POLY1305_SHA256 alone. `cose` has the same limit, because it calls `hash` and ChaCha20-Poly1305.
- `aes256_gcm` needs AES instructions whose time does not depend on their data. Where
  `crypto.aes256_gcm.supported()` is false, `seal` and `open` give `error.Unsupported`. On arm64 the CPU
  also needs FEAT_DIT, and the thread first calls `stdx.platform.set_data_independent_timing`. An arm64 CPU
  without FEAT_DIT never runs `aes256_gcm`.
- One key of `aes256_gcm` seals 2^32 messages at most (SP 800-38D section 8.3). stdx does not count them.
- chapulin's module defines `ch_assert_fail`, the hook its C calls on a failed assertion. The root
  `stdx` references the module in a build with `.crypto = true`. So every program over that build
  keeps the hook, and a program that names no `stdx.crypto` keeps it too. A program must not
  define the hook again. A program that reports a failed assertion its own way declares `pub fn
  chapulinAssertFail` in its root file, as chapulin's docs/zig.md shows.
