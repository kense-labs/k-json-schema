# 有限域契约验证

- 实现提交 `9900824379de7e0a1f7184923a742c8cc1aaeebb`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为验证对象的 required 字段和 properties 基础类型，拒绝不识别的关键词。返回第一个不匹配的字段路径，不做自动类型转换。
- [独立判据及枚举](model.k) 生成 34 个观察值，期望为真的有 17 个，为假的有 17 个。
- 输入边界为枚举 count 取 -8..7 的整数和对应字符串，检验 /count 路径及数值类型。
- 契约文件 SHA-256 为 `2f6f2ef2dbd5816b389cf821bd4774ccf48bbd54288ed91e67e11476288e5ed9`。

## 结果

```text
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
states: 69 generated, 35 distinct, 0 left on queue, depth 2
actions (times enabled): Done=34 Evaluate=34
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        Int n => { return t == "integer" || t == "number"; },` 改为 `        Int n => { return t == "number"; },` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
