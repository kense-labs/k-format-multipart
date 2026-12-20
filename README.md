# k-format-multipart

K0351 · 分块表单 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 7578 multipart/form-data 分块表单解析，提取 Content-Disposition 的 name/filename 与正文载荷，兼容 CRLF/LF 并拒绝缺失头分隔符或 name 属性。

## 架构与安装

根门面 [`format_multipart.k`](format_multipart.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_multipart;`：

```sh
k add kense-labs/k-format-multipart --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_multipart.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖 CRLF/LF 分隔、含/不含 filename、缺失 name 属性与缺失头体空行共 24 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
