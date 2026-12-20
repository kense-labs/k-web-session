# 有限域契约验证

- 实现提交 `0b87c5d1965bb5c793823d7d04a78bd7e3a4d123`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有界服务端会话存储：支持空闲超时、绝对 TTL 到期校验、滑动续期及撤销态拦截。
- [独立判据及枚举](model.k) 生成 28 个观察值，期望为真的有 5 个，为假的有 23 个。
- 输入边界为有效会话、空闲超时、绝对过期、已撤销与未知会话 ID 组合。
- 契约文件 SHA-256 为 `b0af0fc414999d9a689f771bd1ada3afe0f9a144db944e1a611bbbbb9eede022`。

## 结果

```text
states: 55 generated, 28 distinct, 0 left on queue, depth 2
actions (times enabled): Done=27 Evaluate=27
VERDICT: PASS
states: 57 generated, 29 distinct, 0 left on queue, depth 2
actions (times enabled): Done=28 Evaluate=28
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `now_sec >= exp || now_sec >= idle` 改为 `now_sec > exp || now_sec >= idle` 后，第 21 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
