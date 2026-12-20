# k-json-canonical

K0226 · 规范化序列化 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc8785 的 UTF-16 键顺序、字符串转义和有限 binary64 数字规则输出紧凑 JSON，递归处理对象并保持数组顺序。深度限制 0–128。拒绝重复键和数值溢出，调用者需接受 binary64 舍入。未做全量互操作认证，宽对象排序最坏为平方时间。

## 架构与安装

根门面 [`json_canonical.k`](json_canonical.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_canonical;`：

```sh
k add kense-labs/k-json-canonical --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_canonical.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：七个数字样本两两组合，使用固定预期文本核对对象排序、数组顺序、数字文本和三档深度下的失败路径。另测补充平面字符、最小次正规数、幂等性与溢出。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
