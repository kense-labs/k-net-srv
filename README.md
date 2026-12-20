# k-net-srv

K0413 · 服务记录选择 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 2782 SRV 记录解析、最低优先级过滤及确定性权重选择，拒绝非法端口与根点目标 "."。

## 架构与安装

根门面 [`net_srv.k`](net_srv.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import net_srv;`：

```sh
k add kense-labs/k-net-srv --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](net_srv.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：多条 SRV 记录的优先级、权重（含全 0 权重）、端口边界 0..65536 及随机种子组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
