# 有限域契约验证

- 实现提交 `ba92e081321fbc70175356f4052c2362a077c0f0`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为延迟消息投递调度器：校验延迟时长不超过最大窗口并支持到期批量弹出。
- [独立判据及枚举](model.k) 生成 10 个观察值，期望为真的有 3 个，为假的有 7 个。
- 输入边界为延迟秒数边界（负数/0/窗口内/超窗）及队列满载组合。
- 契约文件 SHA-256 为 `fcef41ece70989109fe13afbaaa080c6b03726192e17a5c0bd66af796384ef51`。

## 结果

```text
states: 19 generated, 10 distinct, 0 left on queue, depth 2
actions (times enabled): Done=9 Evaluate=9
VERDICT: PASS
states: 21 generated, 11 distinct, 0 left on queue, depth 2
actions (times enabled): Done=10 Evaluate=10
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `delay_sec < 0 || delay_sec > q.max_delay_sec` 改为 `delay_sec < 0 || delay_sec >= q.max_delay_sec` 后，第 8 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
