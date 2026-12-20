# 有限域契约验证

- 实现提交 `50bd1b24fa3fdff1a8cac285c0b17fe41feba079`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 7578 multipart/form-data 分块表单解析，提取 Content-Disposition 的 name/filename 与正文载荷，兼容 CRLF/LF 并拒绝缺失头分隔符或 name 属性。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 4 个，为假的有 20 个。
- 输入边界为覆盖 CRLF/LF 分隔、含/不含 filename、缺失 name 属性与缺失头体空行共 24 组样本。
- 契约文件 SHA-256 为 `17f96fcf0c21374afed57a8e9d8b024de90696472cea80074736800ed0e888e0`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !ok_n || ne <= ns {` 改为 `if !ok_n && ne <= ns {` 后，第 10 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
