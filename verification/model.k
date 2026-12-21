import std;
import json_canonical from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k = 0;
    let inputs = ["-0", "1.00", "1e-7", "1e21", "2.5e1", "1e-6", "1e-2"];
    let expected = ["0", "1", "1e-7", "1e+21", "25", "0.000001", "0.01"];
    for i in inputs.len { for j in inputs.len { for limit in 3 {
        var src = str(" {\"z\":"); src.append(inputs[i]); src.append(", \"a\":["); src.append(inputs[j]); src.append("]}");
        var want = str("!{\"a\":["); want.append(expected[j]); want.append("],\"z\":"); want.append(expected[i]); want.push(125);
        var out = str("!"); var p = str(""); var off = 0; let rc = json_canonical::canonicalize(src, limit, out, p, off);
        let valid = limit == 2; let ok = if valid { out[..] == want[..] && p.len == 0 } else { out[..] == "!" && rc == 2 && (if limit == 0 { p.len == 0 } else { p[..] == "/a" }) };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
    law(k, true, json_canonical::is_canonical("{\"a\":1,\"b\":2}", 4), json_canonical::canonical_equal("{\"b\":2.0,\"a\":1}", "{\"a\":1,\"b\":2}", 4));
}
