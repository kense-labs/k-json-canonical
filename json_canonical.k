namespace json_canonical;
import std;
import .internal.tree;
import json;
import math;
inline fn canonical_diagnostic(rc: i64) -> const u8[:] { if rc == 6 { return "number outside binary64"; } return tree::message(rc); }
// Valid UTF-8 already sorts by code point. Move E000..FFFF past supplementary characters.
fn rank(c: u8) -> u8 { if c == 238 || c == 239 { return c + 16; } return c; }
fn before(a: const u8[:], b: const u8[:]) -> bool {
    for i in a.len { if i == b.len { return false; } if a[i] != b[i] { return rank(a[i]) < rank(b[i]); } }
    return a.len < b.len;
}
fn number(src: const u8[:], out: u8[>..]&) -> i64 {
    let n = json::scan_number(src, 0); let v = n.value;
    if n.end != src.len || !is_finite(v) { return 6; }
    if v == 0.0 { out.push(48); return 0; }
    if v < 0.0 { out.push(45); }
    var digits: u8[24]; var point = 0;
    let len = float_text::shortest_digits(if v < 0.0 { -v } else { v }, digits[..], point);
    if point > 0 && point <= 21 {
        for i in point { if i < len { out.push(digits[i]); } else { out.push(48); } }
        if len > point { out.push(46); out.append(digits[point..len]); }
    } else if point <= 0 && point >= -5 {
        out.append("0."); for i in 0..(0 - point) { out.push(48); } out.append(digits[0..len]);
    } else {
        out.push(digits[0]); if len > 1 { out.push(46); out.append(digits[1..len]); }
        out.push(101); if point > 0 { out.push(43); } format(out, point - 1);
    }
    return 0;
}
fn quoted(s: const u8[:], out: u8[>..]&) -> i64 {
    var decoded = str(""); var pos = 0; let rc = tree::string_token(s, pos, decoded); if rc != 0 { return rc; }
    json::format_string(out, decoded); return 0;
}
struct Range { first: i64, stop: i64 }
recursive fn emit(src: const u8[:], nodes: const tree::Node[:], keys: const u8[:], ranges: const Range[:], order: const i64[:], id: i64, out: u8[>..]&, path: u8[>..]&, offset: i64&) -> i64 {
    let n = nodes[id]; let s = src[n.start..n.stop];
    if n.kind == 34 { return quoted(s, out); }
    if n.kind == 45 || ascii::is_digit(n.kind) { offset = n.start; return number(s, out); }
    if n.kind != 91 && n.kind != 123 { out.append(s); return 0; }
    out.push(n.kind);
    let r = ranges[id];
    for i in r.first..r.stop {
        if i > r.first { out.push(44); }
        let child = order[i]; let c = nodes[child]; let key = keys[c.key..c.end_key];
        if n.kind == 123 { json::format_key(out, key); }
        let saved = path.len; tree::segment(path, key);
        let rc = emit(src, nodes, keys, ranges, order, child, out, path, offset); if rc != 0 { return rc; }
        while path.len > saved { path.pop(); }
    }
    out.push(n.kind + 2); return 0;
}
fn canonicalize(src: const u8[:], limit: i64, out: u8[>..]&, path: u8[>..]&, offset: i64&) -> i64 {
    var nodes: tree::Node[>..] = []; var keys = str(""); let rc = tree::parse(src, limit, nodes, keys, path, offset); if rc != 0 { return rc; }
    var order: i64[>..]        = []; var ranges: Range[>..] = [];
    for id in nodes.len {
        let first = order.len; var j = id + 1;
        while j < nodes[id].next {
            let n = nodes[j]; var pos = order.len; order.push(j);
            if nodes[id].kind == 123 {
                while pos > first {
                    let prev = nodes[order[pos - 1]];
                    if !before(keys[n.key..n.end_key], keys[prev.key..prev.end_key]) { break; }
                    order[pos] = order[pos - 1]; pos -= 1;
                }
                order[pos] = j;
            }
            j = n.next;
        }
        ranges.push(Range { first: first, stop: order.len });
    }
    var result = str(""); let status = emit(src, nodes, keys, ranges, order, 0, result, path, offset);
    if status == 0 { out.append(result); offset = src.len; } return status;
}
