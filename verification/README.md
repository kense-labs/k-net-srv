# 有限域契约验证

- 实现提交 `eb325a8343b3fb8b27649dbf8114df09a7fab0dc`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 2782 SRV 记录解析、最低优先级过滤及确定性权重选择，拒绝非法端口与根点目标 "."。
- [独立判据及枚举](model.k) 生成 40 个观察值，期望为真的有 15 个，为假的有 25 个。
- 输入边界为多条 SRV 记录的优先级、权重（含全 0 权重）、端口边界 0..65536 及随机种子组合。
- 契约文件 SHA-256 为 `4c6bc7fcc31326bb1367eb8f50a1a16c8d7ba1e0edbd24db16cf5c0363ea39a5`。

## 结果

```text
states: 79 generated, 40 distinct, 0 left on queue, depth 2
actions (times enabled): Done=39 Evaluate=39
VERDICT: PASS
states: 81 generated, 41 distinct, 0 left on queue, depth 2
actions (times enabled): Done=40 Evaluate=40
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `port < 1 || port > 65535` 改为 `port < 0 || port > 65535` 后，第 15 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
