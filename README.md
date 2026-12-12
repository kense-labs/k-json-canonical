# k-json-canonical

K0226 · 规范化序列化 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc8785 的 UTF-16 键顺序、字符串转义和有限 binary64 数字规则输出紧凑 JSON，递归处理对象并保持数组顺序。深度限制 0–128。拒绝重复键和数值溢出，调用者需接受 binary64 舍入。未做全量互操作认证，宽对象排序最坏为平方时间。

## 使用与验证

在消费项目运行 `k add kense-labs/k-json-canonical` 和 `k lock`，然后在源码中使用 `import json_canonical;`。

[实现](json_canonical.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

七个数字样本两两组合，使用固定预期文本核对对象排序、数组顺序、数字文本和三档深度下的失败路径。另测补充平面字符、最小次正规数、幂等性与溢出。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
