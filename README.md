# 双阈值三支决策 · Lean 4

**得分刚好等于上阈值时，应该进入哪一档？** 取下阈值 30、上阈值 70。如果把中间区域写成 `30 ≤ s ≤ 70`，得分 70 同时满足「轻量确认」和「自动接受」。程序按顺序执行，仍然只会返回一个动作。要发现这个问题，需要把区间定义和程序分开检查。

[查看完整证明](ThreeWay.lean) · [边界测试与反例](ThreeWay.lean#L72-L83) · [本地检查记录](verification.txt) · [自动验证配置](.github/workflows/verify.yml)

## 从区间到程序

固定预测类别，设下阈值为 `L`、上阈值为 `U`，且 `L ≤ U`。[`region`](ThreeWay.lean#L19-L22) 定义每个动作适用的条件，[`route`](ThreeWay.lean#L26-L27) 先检查上阈值，再检查下阈值。

| 得分条件 | 示例（L = 30，U = 70） | 动作 |
|---|---|---|
| `s < L` | 29 | `neg` 独立处理 |
| `L ≤ s < U` | 30、69 | `bnd` 轻量确认 |
| `U ≤ s` | 70 | `pos` 自动接受 |

证明的关键是 `region L U s a ↔ route L U s = a`。从右往左，用程序的返回值证明至少有一个动作适用；从左往右，证明所有适用的动作都等于该返回值。这样就得到了唯一性。

| 定理 | 检查的性质 |
|---|---|
| [`correct`](ThreeWay.lean#L30-L37) | 每个动作的区间条件与程序选择该动作等价 |
| [`exactlyOne`](ThreeWay.lean#L40-L44) | 对任意得分，恰有一个动作适用 |
| [`noMiddle`](ThreeWay.lean#L48-L50) | 两阈值重合时，中间区域为空 |
| [`atUpper`](ThreeWay.lean#L52-L53) | 得分等于上阈值时自动接受 |
| [`acceptSubset`](ThreeWay.lean#L56-L60) | 固定下阈值，提高上阈值不会扩大自动接受集合 |
| [`integerCase`](ThreeWay.lean#L63-L70) | 对任意整数得分和有序整数阈值，实例化唯一性定理 |

如果颠倒阈值，比如 `L = 70, U = 30`，得分 50 同时满足 `neg` 和 `pos`。这个反例说明了 `L ≤ U` 在证明中的作用。

## 复现

安装 [elan](https://github.com/leanprover/elan) 后，在仓库根目录运行：

```sh
lean -DwarningAsError=true ThreeWay.lean
```

项目固定使用 Lean 4.19.0，仅依赖自带的 `Std`。Windows 可双击 `Check.cmd`。运行 `python3 verify.py`（Windows 可用 `python verify.py`）还会检查工具链版本和六份公理报告。每次推送及提交拉取请求时，GitHub Actions 执行同一检查。

`noMiddle` 不依赖公理；`integerCase` 使用 `propext`、`Classical.choice`、`Quot.sound`；其余四项只使用 `propext`。检查脚本会拒绝 `sorryAx` 等额外依赖。

## 范围与来源

本练习取自 *Class-Balanced Three-Way Decisions for Selective Text Classification* 的推理规则，Lean 代码由 AI 智能体根据论文规则生成。抽象证明使用 [`OrderFacts`](ThreeWay.lean#L14-L17) 中显式列出的序性质，程序使用可判定的 `≤`。验证范围限于得分分流规则，不涉及训练、阈值校准、类别接受率或准确率。
