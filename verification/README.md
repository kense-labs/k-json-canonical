# 有限域契约验证

- 实现提交 `60ea69140acf0121e41b400ffb44d4c208481268`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc8785 的 UTF-16 键顺序、字符串转义和有限 binary64 数字规则输出紧凑 JSON，递归处理对象并保持数组顺序。深度限制 0–128。拒绝重复键和数值溢出，调用者需接受 binary64 舍入。未做全量互操作认证，宽对象排序最坏为平方时间。
- [独立判据及枚举](model.k) 生成 148 个观察值，期望为真的有 50 个，为假的有 98 个。
- 输入边界为七个数字样本两两组合，使用固定预期文本核对对象排序、数组顺序、数字文本和三档深度下的失败路径。另测补充平面字符、最小次正规数、幂等性与溢出。
- 契约文件 SHA-256 为 `93cda20607d0bedc906696c539f2d4afd20ec8e7a3d7f66151f39c82d47c7472`。

## 结果

```text
states: 295 generated, 148 distinct, 0 left on queue, depth 2
actions (times enabled): Done=147 Evaluate=147
VERDICT: PASS
states: 297 generated, 149 distinct, 0 left on queue, depth 2
actions (times enabled): Done=148 Evaluate=148
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    for i in m { if a[i] != b[i] { return rank(a[i]) < rank(b[i])` 改为 `    for i in m { if a[i] != b[i] { return rank(a[i]) > rank(b[i])` 后，第 2 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
