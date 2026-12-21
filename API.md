# `json_schema` API

Namespace: `json_schema`

## Public Functions

- `type_of(v: json::Node&) -> const u8[:]` — Returns the JSON type name (`"integer"`, `"number"`, `"boolean"`, `"string"`, `"null"`, `"object"`, `"array"`).
- `is_valid_type_name(t: const u8[:]) -> bool` — Returns `true` if `t` is a recognized JSON Schema type name.
- `matches(v: json::Node&, t: const u8[:]) -> bool` — Returns `true` if `v` matches type `t` (`integer` also matches `number`).
- `validate_node(spec: json::Node&, root: json::Node&) -> u8[>..]` — Validates an already-parsed JSON node against an already-parsed schema node. Returns `""` on success, `"#schema"` if the schema is invalid, or the JSON Pointer path of the first failing value.
- `validate(schema: const u8[:], value: const u8[:]) -> u8[>..]` — Parses and validates `value` against `schema`. Returns `""` on success, `"#schema"` / `"#json"` on parse or schema errors, or the failing path.
- `is_valid(schema: const u8[:], value: const u8[:]) -> bool` — Convenience wrapper returning `validate(schema, value).len == 0`.
- `is_valid_schema(schema: const u8[:]) -> bool` — Returns `true` if `schema` parses as a valid schema object.

## Supported Schema Keywords

- `type` (all 7 JSON types)
- `required` (array of strings)
- `properties` (recursive sub-schemas)
- `additionalProperties` (`bool`)
- `items` (recursive array element schema)
- `minimum`, `maximum` (numeric bounds)
- `minLength`, `maxLength` (string length bounds)
