# k-json-schema

K 语言的模式校验库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

验证对象的 required 字段和 properties 基础类型，拒绝不识别的关键词。返回第一个不匹配的字段路径，不做自动类型转换。

## 使用

```k
import json_schema from "kense-labs/k-json-schema@main";
```

[实际接口](json_schema.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为枚举 count 取 -8..7 的整数和对应字符串，检验 /count 路径及数值类型。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
