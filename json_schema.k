namespace json_schema;

import std;
import json;

inline fn matches(v: json::Node&, t: const u8[:]) -> bool {
    match v.val {
        Int n => { return t == "integer" || t == "number"; },
        Num f => { return t == "number"; },
        Bool b => { return t == "boolean"; },
        Str s => { return t == "string"; },
        Null => { return t == "null"; },
        Obj o => { return t == "object"; },
        Arr a => { return t == "array"; },
    }
}
inline fn validate(schema: const u8[:], value: const u8[:]) -> u8[>..] {
    var sd: json::Node[>..] = []; var s: u8[>..] = []; var vd: json::Node[>..] = []; var v: u8[>..] = [];
    let spec, err = json::parse(schema, sd, s); guard spec else { return str("#schema"); }
    let root, reason = json::parse(value, vd, v); guard root else { return str("#json"); }
    if !matches(spec, "object") { return str("#schema"); }
    var x = spec.first; while x { if x.key != "type" && x.key != "properties" && x.key != "required" { return str("#schema"); } x .= x.next; }
    let t, ok = json::as_string(json::member(spec, "type"));
    if !ok || t != "object" { return str("#schema"); }
    if !matches(root, t) { return str("/"); }
    let req = json::member(spec, "required");
    if req { if !matches(req, "array") { return str("#schema"); } var f = req.first; while f {
        let key, good = json::as_string(f); if !good { return str("#schema"); }
        if !json::member(root, key) { return str("/", key); } f .= f.next; } }
    let props = json::member(spec, "properties");
    if props { if !matches(props, "object") { return str("#schema"); }
        var p = props.first; while p {
            let name, good = json::as_string(json::member(p, "type"));
            let single = p.first; if !good || !single || single.next { return str("#schema"); }
            let member = json::member(root, p.key);
            if member && !matches(member, name) { return str("/", p.key); }
            p .= p.next;
        } }
    return str("");
}
