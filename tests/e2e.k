import std;
import json;
import json_schema from "..";

fn main() {
    let s = "{\"type\":\"object\",\"required\":[\"count\"],\"properties\":{\"count\":{\"type\":\"integer\"}}}";
    assert(json_schema::validate(s, "{\"count\":3}").len == 0);
    assert(json_schema::validate(s, "{\"count\":\"3\"}") == "/count");
    assert(json_schema::validate(s, "{}") == "/count");
    assert(json_schema::validate(s, "[") == "#json");
    assert(json_schema::validate("{\"type\":\"object\",\"properties\":{\"x\":{\"type\":\"number\"}}}", "{\"x\":1.5}").len == 0);

    // is_valid & is_valid_schema
    assert(json_schema::is_valid(s, "{\"count\":42}"));
    assert(!json_schema::is_valid(s, "{\"count\":\"bad\"}"));
    assert(json_schema::is_valid_schema(s));
    assert(!json_schema::is_valid_schema("{\"unknown\":1}"));
    assert(!json_schema::is_valid_schema("["));

    // additionalProperties
    let strict = "{\"type\":\"object\",\"properties\":{\"a\":{\"type\":\"integer\"}},\"additionalProperties\":false}";
    assert(json_schema::is_valid(strict, "{\"a\":1}"));
    assert(json_schema::validate(strict, "{\"a\":1,\"b\":2}") == "/b");

    // numeric bounds & string lengths
    let num_s = "{\"type\":\"integer\",\"minimum\":0,\"maximum\":10}";
    assert(json_schema::is_valid(num_s, "5"));
    assert(json_schema::validate(num_s, "-1") == "/");
    assert(json_schema::validate(num_s, "11") == "/");

    let str_s = "{\"type\":\"string\",\"minLength\":2,\"maxLength\":4}";
    assert(json_schema::is_valid(str_s, "\"abc\""));
    assert(json_schema::validate(str_s, "\"a\"") == "/");
    assert(json_schema::validate(str_s, "\"abcde\"") == "/");

    // array items
    let arr_s = "{\"type\":\"array\",\"items\":{\"type\":\"integer\"}}";
    assert(json_schema::is_valid(arr_s, "[1,2,3]"));
    assert(json_schema::validate(arr_s, "[1,\"x\",3]") == "/1");

    // validate_node & type_of
    var sd: json::Node[>..] = [];
    var sb: u8[>..] = [];
    var vd: json::Node[>..] = [];
    var vb: u8[>..] = [];
    let spec, _ = json::parse(s, sd, sb);
    let root, _ = json::parse("{\"count\":7}", vd, vb);
    guard spec else { assert(false); }
    guard root else { assert(false); }
    assert(json_schema::type_of(root) == "object");
    assert(json_schema::validate_node(spec, root).len == 0);

    print("E2E OK");
}
