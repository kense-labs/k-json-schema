import std;
import json_schema from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let s = "{\"type\":\"object\",\"properties\":{\"count\":{\"type\":\"integer\"}}}";
    for i in 32 { let q = if i < 16 { "" } else { "\"" }; let e = json_schema::validate(s, str("{\"count\":", q, i % 16 - 8, q, "}")); law(i, i < 16, e.len == 0, e.len == 0 || e == "/count"); }
}
