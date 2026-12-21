namespace json_schema;

import std;
import json;

inline fn type_of(v: json::Node&) -> const u8[:] {
    match v.val {
        Int n => { return "integer"; },
        Num f => { return "number"; },
        Bool b => { return "boolean"; },
        Str s => { return "string"; },
        Null => { return "null"; },
        Obj o => { return "object"; },
        Arr a => { return "array"; },
    }
}

inline fn is_valid_type_name(t: const u8[:]) -> bool {
    return t == "integer" || t == "number" || t == "boolean" || t == "string" || t == "null" || t == "object" || t == "array";
}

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

recursive fn check_schema_node(spec: json::Node&) -> bool {
    if !matches(spec, "object") { return false; }
    var x = spec.first;
    var has_type = false;
    while x {
        let k = x.key;
        if k == "type" {
            let t, ok = json::as_string(x);
            if !ok || !is_valid_type_name(t) { return false; }
            has_type = true;
        } else if k == "required" {
            if !matches(x, "array") { return false; }
            var f = x.first;
            while f {
                let _, good = json::as_string(f);
                if !good { return false; }
                f .= f.next;
            }
        } else if k == "properties" {
            if !matches(x, "object") { return false; }
            var p = x.first;
            while p {
                if !check_schema_node(p) { return false; }
                p .= p.next;
            }
        } else if k == "additionalProperties" {
            let _, good = json::as_bool(x);
            if !good { return false; }
        } else if k == "items" {
            if !check_schema_node(x) { return false; }
        } else if k == "minimum" || k == "maximum" {
            if !matches(x, "number") { return false; }
        } else if k == "minLength" || k == "maxLength" {
            if !matches(x, "integer") { return false; }
        } else {
            return false;
        }
        x .= x.next;
    }
    return has_type;
}

inline fn num_val(v: json::Node&) -> f64 {
    let iv, ok = json::as_i64(v);
    if ok { return iv as f64; }
    let fv, _ = json::as_f64(v);
    return fv;
}

inline fn push_byte(path: u8[256]& , plen: i64& , b: u8) {
    if plen < 256 {
        path[plen] = b;
        plen += 1;
    }
}

inline fn push_seg(path: u8[256]& , plen: i64& , seg: const u8[:]) {
    push_byte(path, plen, 47);
    for b in seg { push_byte(path, plen, b); }
}

inline fn push_idx(path: u8[256]& , plen: i64& , idx: i64) {
    push_byte(path, plen, 47);
    if idx == 0 { push_byte(path, plen, 48); return; }
    var buf: u8[24] = [0; 24];
    var n: i64 = 0;
    var v = idx;
    while v > 0 {
        buf[n] = (48 + (v % 10)) as u8;
        v /= 10;
        n += 1;
    }
    var i = n - 1;
    while i >= 0 {
        push_byte(path, plen, buf[i]);
        i -= 1;
    }
}

recursive fn validate_at(spec: json::Node&, root: json::Node&, path: u8[256]& , plen: i64& ) -> bool {
    let t, _ = json::as_string(json::member(spec, "type"));
    if !matches(root, t) {
        if plen == 0 { push_byte(path, plen, 47); }
        return false;
    }

    if t == "string" {
        let s, _ = json::as_string(root);
        let minl = json::member(spec, "minLength");
        if minl {
            let m, _ = json::as_i64(minl);
            if s.len < m {
                if plen == 0 { push_byte(path, plen, 47); }
                return false;
            }
        }
        let maxl = json::member(spec, "maxLength");
        if maxl {
            let m, _ = json::as_i64(maxl);
            if s.len > m {
                if plen == 0 { push_byte(path, plen, 47); }
                return false;
            }
        }
        return true;
    }

    if t == "integer" || t == "number" {
        let v = num_val(root);
        let minv = json::member(spec, "minimum");
        if minv && v < num_val(minv) {
            if plen == 0 { push_byte(path, plen, 47); }
            return false;
        }
        let maxv = json::member(spec, "maximum");
        if maxv && v > num_val(maxv) {
            if plen == 0 { push_byte(path, plen, 47); }
            return false;
        }
        return true;
    }

    if t == "array" {
        let items = json::member(spec, "items");
        if items {
            var el = root.first;
            var idx: i64 = 0;
            while el {
                let mark = plen;
                push_idx(path, plen, idx);
                if !validate_at(items, el, path, plen) { return false; }
                plen = mark;
                el .= el.next;
                idx += 1;
            }
        }
        return true;
    }

    if t == "object" {
        let req = json::member(spec, "required");
        if req {
            var f = req.first;
            while f {
                let key, _ = json::as_string(f);
                if !json::member(root, key) {
                    push_seg(path, plen, key);
                    return false;
                }
                f .= f.next;
            }
        }
        let props = json::member(spec, "properties");
        if props {
            var p = props.first;
            while p {
                let member = json::member(root, p.key);
                if member {
                    let mark = plen;
                    push_seg(path, plen, p.key);
                    if !validate_at(p, member, path, plen) { return false; }
                    plen = mark;
                }
                p .= p.next;
            }
        }
        let addp = json::member(spec, "additionalProperties");
        if addp {
            let allow, _ = json::as_bool(addp);
            if !allow {
                var m = root.first;
                while m {
                    if !props || !json::member(props, m.key) {
                        push_seg(path, plen, m.key);
                        return false;
                    }
                    m .= m.next;
                }
            }
        }
        return true;
    }

    return true;
}

inline fn validate_node(spec: json::Node&, root: json::Node&) -> u8[>..] {
    if !check_schema_node(spec) { return str("#schema"); }
    var path: u8[256] = [0; 256];
    var plen: i64 = 0;
    if validate_at(spec, root, path, plen) { return str(""); }
    return str(path[0..plen]);
}

inline fn validate(schema: const u8[:], value: const u8[:]) -> u8[>..] {
    var sd: json::Node[>..] = [];
    var s: u8[>..] = [];
    var vd: json::Node[>..] = [];
    var v: u8[>..] = [];
    let spec, err = json::parse(schema, sd, s);
    guard spec else { return str("#schema"); }
    let root, reason = json::parse(value, vd, v);
    guard root else { return str("#json"); }
    if !check_schema_node(spec) { return str("#schema"); }
    var path: u8[256] = [0; 256];
    var plen: i64 = 0;
    if validate_at(spec, root, path, plen) { return str(""); }
    return str(path[0..plen]);
}

inline fn is_valid(schema: const u8[:], value: const u8[:]) -> bool {
    return validate(schema, value).len == 0;
}

inline fn is_valid_schema(schema: const u8[:]) -> bool {
    var sd: json::Node[>..] = [];
    var s: u8[>..] = [];
    let spec, err = json::parse(schema, sd, s);
    guard spec else { return false; }
    return check_schema_node(spec);
}
