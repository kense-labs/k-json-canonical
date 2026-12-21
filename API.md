# `json_canonical` API

Namespace: `json_canonical`

## Public Functions

- `canonical_diagnostic(rc: i64) -> const u8[:]` — Returns a human-readable error message for status code `rc`.
- `compare_keys(a: const u8[:], b: const u8[:]) -> i64` — Compares UTF-8 object keys in RFC 8785 UTF-16 code-unit order (`-1`, `0`, `1`).
- `canonicalize(src: const u8[:], limit: i64, out: u8[>..]&, path: u8[>..]&, offset: i64&) -> i64` — Canonicalizes JSON `src` per RFC 8785 (JCS) with maximum nesting depth `limit`, appending to `out` on success (`rc == 0`).
- `canonicalize_str(src: const u8[:], limit: i64) -> u8[>..], i64` — Convenience wrapper returning `(canonical_bytes, rc)`.
- `is_canonical(src: const u8[:], limit: i64) -> bool` — Returns `true` if `src` is already in RFC 8785 canonical form.
- `canonical_equal(a: const u8[:], b: const u8[:], limit: i64) -> bool` — Returns `true` if `a` and `b` have identical RFC 8785 canonical representations.
