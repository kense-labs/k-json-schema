import std;
import json_schema from "..";

fn main() {
    let s = "{\"type\":\"object\",\"required\":[\"count\"],\"properties\":{\"count\":{\"type\":\"integer\"}}}";
    assert(json_schema::validate(s, "{\"count\":3}").len == 0); assert(json_schema::validate(s, "{\"count\":\"3\"}") == "/count"); assert(json_schema::validate(s, "{}") == "/count"); assert(json_schema::validate(s, "[") == "#json");
    assert(json_schema::validate("{\"type\":\"object\",\"properties\":{\"x\":{\"type\":\"number\"}}}", "{\"x\":1.5}").len == 0);
    print("E2E OK");
}
