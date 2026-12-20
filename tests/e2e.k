import std;
import json_canonical from "..";
fn check(src: const u8[:], want: const u8[:]) {
    var out = str(""); var p = str(""); var off = 0;
    assert(json_canonical::canonicalize(src, 8, out, p, off) == 0 && out[..] == want);
    var again = str(""); assert(json_canonical::canonicalize(out, 8, again, p, off) == 0 && again[..] == want);
}
fn main() {
    check("{\"\\ue000\":null,\"😀\":[-0,1.20],\"a\":\"\\u0041\"}", "{\"a\":\"A\",\"😀\":[0,1.2],\"\":null}");
    check("[1e-6,1e-7,1e20,1e21,5e-324]", "[0.000001,1e-7,100000000000000000000,1e+21,5e-324]");
    var out = str("!"); var p = str(""); var off = 0;
    assert(json_canonical::canonical_diagnostic(json_canonical::canonicalize("{\"x\":[[]]}", 2, out, p, off)) == "depth limit" && p[..] == "/x/0");
    assert(json_canonical::canonicalize("[1e999]", 1, out, p, off) == 6 && p[..] == "/0" && off == 1 && out[..] == "!");
    check(" { \"b\": 1,\"a\":0 }", "{\"a\":0,\"b\":1}");
    check("{\"ab\":1,\"a\":2}", "{\"a\":2,\"ab\":1}");
    print("E2E OK");
}
