# k-db-cassandra

K0647 · 宽列表存储 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Cassandra 宽列分区一致性读取器，校验复制因子与存活副本满足一致性级别(ONE/QUORUM/ALL)并按聚类键范围分页。

## 架构与安装

根门面 [`db_cassandra.k`](db_cassandra.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import db_cassandra;`：

```sh
k add kense-labs/k-db-cassandra --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](db_cassandra.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：一致性级别 1..3、存活副本 1..3、聚类范围组合共 45 组分区读取。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
