import std;
import json_schema from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let s = "{\"type\":\"object\",\"properties\":{\"count\":{\"type\":\"integer\"}}}";
    for i in 32 {
        let q = if i < 16 { "" } else { "\"" };
        let e = json_schema::validate(s, str("{\"count\":", q, i % 16 - 8, q, "}"));
        law(i, i < 16, e.len == 0, e.len == 0 || e == "/count");
    }
    let strict = "{\"type\":\"object\",\"properties\":{\"a\":{\"type\":\"integer\",\"minimum\":0}},\"additionalProperties\":false}";
    law(32, true, json_schema::is_valid_schema(strict), json_schema::is_valid(strict, "{\"a\":5}"));
    law(33, false, json_schema::is_valid(strict, "{\"a\":-1}"), json_schema::validate(strict, "{\"a\":1,\"b\":2}") == "/b");
}
