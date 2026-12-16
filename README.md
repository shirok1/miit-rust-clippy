# Rust 编码规则报批稿与 Clippy 对照

[逐条对照](#逐条对照) · [试用配置](#如何试用) · [修订建议](#报批稿修订建议) · [Clippy 上游贡献](#上游贡献优先级) · [样例验证](#小样本验证)

本仓库逐条分析工信部公示的[《信息技术 程序设计语言 Rust 编码规则》报批稿](https://std.miit.gov.cn/kjsStandproject/front/zxd/gsBatch/pdf?bzNo=2025-1115T-SJ)（项目号 `2025-1115T-SJ`），提供一份可合并到 `Cargo.toml` 的 [lint 配置片段](Cargo.lints.toml)。这是独立技术评审，配置通过不能证明符合全部条款。

**61 条规则中，42 条可借助 Clippy 或 rustc 检查。** 其中 36 条有相关 Clippy 检查，另有 6 条仅找到相关 rustc 检查。只有 3 条的核心要求与现有检查较直接对应。第 15 章的 22 条安全规则中，16 条能部分提示，2 条适合扩展，4 条主要靠人工审查。

<details>
<summary>原稿版本与页码</summary>

报批稿封面的标准编号及发布日期仍为占位符。表中采用文件印刷页码，PDF 阅读器页序需加 8。原文件 SHA-256 为 `ca53c09d555dc0f65c84c3abaf33105bb03d48888633e7cd642b5c01b5738045`。

</details>

## 如何理解数字

以第 6 至 15 章每个加粗的编号规则为一条。第 12、13 章各计一条，子项、表格和例子不单独计数。分档是工程判断，未测算检出率。

| 分档 | 条数 | 判断依据 |
|---|---:|---|
| 直接 | 3 | 现有检查可直接判别核心模式，仍受版本及代码形态影响 |
| 部分 | 39 | 能发现特定写法，仍有例外、漏报或需配置的检查 |
| 扩展 | 10 | 主要使用 rustfmt、源码脚本、编译测试或自定义分析 |
| 人工 | 9 | 主要依赖业务语义、接口契约、设计意图或跨语言证据 |

## 报批稿修订建议

**优先复核 7 条规则中的安全示例**，见 11.5、15.1.7、15.2.1、15.2.2、15.2.7、15.4.3、15.4.4。其中 15.2.1、15.2.7 和 15.4.3 的正例都把裸指针交给安全函数，却依赖调用者保证函数无法自行检查的条件。建议按 [Rust 对安全义务的划分](https://doc.rust-lang.org/reference/unsafe-keyword.html) 统一修订，并与 15.1.3 对齐。

各章表格最后一列按主要问题分类。**安全** 7 条涉及未定义行为或缺失的安全前提，**勘误** 19 条涉及技术解释或示例错误，**澄清** 19 条建议写明适用边界，**放宽** 10 条建议保留合理例外。其余 6 条以“—”表示本轮未提出具体修改。这些是对[报批稿](https://std.miit.gov.cn/kjsStandproject/front/zxd/gsBatch/pdf?bzNo=2025-1115T-SJ)的审阅意见，独立于工具覆盖程度与上游 PR 状态。

表中页码指规则起始页，建议中另列的页码指示例所在页。用 Rust 1.98.0 开启溢出检查验证了三个简化场景。10.2 的最小整数除以 −1 和 15.4.2 的最小有符号偏移量取负均触发 panic，14.6 的宏实参在选中分支被求值两次。涉及无效指针的示例仅作静态审阅。

## 上游贡献优先级

优先考虑 **14.6 宏匹配误报** 和 **8.5 格式化递归漏报**。两者均在 Rust 1.98.0 上复现，相关源码、已有 PR 和讨论链接见逐条对照表的“Clippy 上游贡献”列。

截至 2026-12-16，已对照 [Clippy 主分支 7086039](https://github.com/rust-lang/rust-clippy/tree/708603950e9233489b3a49e43d8ff4210ade8a23)、当时 377 个开放 PR 及相关历史 PR 和 Issue。按具体问题查重，同一条款可能同时有可做的改进和已有人处理的方向。优先项与候选项均未查到同范围 PR，检索可能遗漏描述不同的工作。

## 小样本验证

在独立、无依赖的 Rust 2024 库中，用 rustc 1.98.0 和 Clippy 0.1.98（88d9e12ae）核对全部 lint 名称并运行代表性正反例。包括从原稿提取和按其意图简化的片段，只编译检查，未执行危险示例。表中“未报”专指对应检查，其他告警不计入。验证仅覆盖选定样例。

| 条款 | 输入 | 观察与决策 |
|---|---|---|
| 6.4 | 非 Copy 类型上的 `as_str(self)`、`to_my_string(&mut self)`、`into_my_string(&self)` | 三个反例均触发 `wrong_self_convention`。保留对返回值的复核。 |
| 7.2 | 同一操作前分别写 `// # Safety` 加下一行中文说明、`// SAFETY: 中文说明` | 前者触发 `undocumented_unsafe_blocks`，后者通过。块前用后者，公开 unsafe API 文档仍用 `/// # Safety`。 |
| 8.1.1、8.2、10.4 | 内部可变的 AtomicUsize 常量、布尔字面量比较与断言、省略 ABI 的外部声明 | 分别命中常量、布尔和 ABI 诊断。其中 ABI 由 rustc 检查。 |
| 8.3.1 | 已注明类型的 64.0 从 f64 转 f32、10000 从 i64 转 i16 | 两个正例都触发 `cast_possible_truncation`。风险告警不能直接定违规。 |
| 8.4.2 | 对固定数组先判断 `idx < data.len()` 再读 `data[idx]` | 仍触发 `indexing_slicing`。按原文允许有边界证明的下标。 |
| 8.5 | 在 `Display::fmt` 内分别调用 `self.to_string()` 和 `ToString::to_string(self)` | 只检出前者。另测 `LowerHex::fmt` 内用 `{self:x}` 格式化自身，也未检出递归。 |
| 8.6 | 局部推导 `Rc::new(Box::new(0i32))` | 未触发 `redundant_allocation`。 |
| 9.2 | 负数分支直接 continue，跳过索引递增 | 没有循环终止告警，另有下标与算术提示。需检查每条回到循环头的路径。 |
| 12 | 固定字符串“42”解析后 unwrap 与创建文件后 unwrap | 两者均触发 `unwrap_used`。一个是原稿正例，一个是可恢复的 I/O 错误。 |
| 14.6 | 导出宏在匹配部分按字面匹配 `crate::abc` | 原代码通过。Clippy 将替换为 `$crate::abc` 标为可自动应用，按建议替换后原调用无法匹配，编译失败。 |
| 15.3.3 | 将 `std::thread::sleep` 加入禁用列表 | 普通函数和异步函数同时报警，需区分上下文。 |
| 15.3.4 | 单独构造 `Mutex::new(0usize)` 和第 43–44 页的 Arc 嵌套反例 | 单独构造触发 `mutex_atomic`，嵌套原例没有对应诊断。 |

## 如何试用

在仓库根目录运行 `sh verify.sh`，可在临时 Cargo 包中验证当前工具链是否识别配置，并检查两条代表性规则。需要安装 Rust、Cargo 和 Clippy。脚本以离线模式运行，退出时删除临时包。本文的验证基线是 Rust 1.98.0，其他版本的 lint 名称和行为可能变化。

1. 合并同目录的 [Cargo 配置片段](Cargo.lints.toml) 到单包的 `Cargo.toml`，保留项目原有更严格设置。Cargo 不会自动加载这个片段文件。[多包工作区](https://doc.rust-lang.org/cargo/reference/workspaces.html#the-lints-table)可将两个表改为 `[workspace.lints.rust]` 和 `[workspace.lints.clippy]`，各成员通过 `[lints]` 下的 `workspace = true` 继承。
2. 片段显式列出 55 个 Clippy 和 16 个 rustc 检查，包括默认已启用项。15 个 deny、56 个 warn 为试用选择。保留工具链的强检查，对内部可变常量声明、缺失 ABI、unsafe 函数内缺少显式 unsafe 块提高级别。旧版项目需留意 `static_mut_refs` 也设为 deny。第 8.2 条等“宜”类建议先提示。
3. 在根目录执行以下命令。第二条建议按生产环境补充目标平台和 feature 组合。先观察新增告警，避免整体使用 `-D warnings` 或开启全部 restriction。例外应在最小范围写明可核验的理由。

   ```sh
   cargo fmt --all -- --check
   cargo clippy --workspace --all-targets
   ```

4. 第 15.2.6、15.2.7、15.3.3 条依赖实际路径，片段自身没有禁用列表。需要时在 `clippy.toml` 中按项目绑定配置。下例仅供试验，会同时提示同步调用。FFI 需按实际 crate 路径配置，并验证自声明、转发与重命名函数。

   ```toml
   disallowed-methods = [
     { path = "std::thread::sleep", reason = "核查是否阻塞异步执行线程" },
   ]
   ```

5. 以下是项目内部可补充的检查。第 15.3.3 条按函数解析结果和异步上下文定位阻塞调用，单测区分普通函数、异步块和隔离执行的闭包。第 10.3 条先限定项目已标记的关键类型，再查 `must_use` 及非空原因。第 14.4、14.6 条检查展开前的宏路径，并以调用方同名遮蔽做跨包编译测试。需要类型信息时可用 [Dylint](https://github.com/trailofbits/dylint) 单独运行自定义 lint，固定匹配的工具链。跨语言释放责任、线程安全和敏感数据副本仍需评审。

配置依据见 [Clippy 配置说明](https://doc.rust-lang.org/clippy/configuration.html)、[路径禁用参数](https://doc.rust-lang.org/clippy/lint_configuration.html#disallowed-methods)、[Clippy 分组说明](https://doc.rust-lang.org/clippy/lints.html#restriction)和 [rustc 的 missing_abi](https://doc.rust-lang.org/rustc/lints/listing/warn-by-default.html#missing-abi)。

## 逐条对照

[6 标识符命名](#section-6) · [7 格式与注释](#section-7) · [8 数据类型](#section-8) · [9 表达式与流程控制](#section-9) · [10 函数](#section-10) · [11 泛型与特型](#section-11) · [12 出错处理](#section-12) · [13 模块](#section-13)

[14 宏](#section-14) · [15.1 `unsafe` 关键字](#section-15-1) · [15.2 外部函数接口](#section-15-2) · [15.3 并发与并行](#section-15-3) · [15.4 内存与指针](#section-15-4)

未标 rustc 的检查名均属于 Clippy。页码指规则开始页。“现有检查”沿用 Rust 1.98 的试用基线，破折号表示未选取相关内置检查。“Clippy 上游贡献”列的破折号表示本轮未单列贡献方向，不代表没有相关 PR。

<a id="section-6"></a>

### 6　标识符命名

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 6.1 | 2 | 命名的语义与肯定形式 | 人工 | — | 领域词表能筛出禁用词，无法判断名字是否准确。 | — | **放宽**　将英文语法与肯定形式列为默认建议，允许领域术语和外部协议沿用原名。 |
| 6.2 | 2 | 表1的命名风格 | 部分 | rustc `non_snake_case`、rustc `non_camel_case_types`、rustc `non_upper_case_globals` | 另查包名、文件名、宏、构造函数前缀与生命周期。 | — | **放宽**　表 1 应区分包名、crate 名和 Rust 标识符。允许连字符包名，并为生成代码和外部绑定保留例外。 |
| 6.3 | 2 | 表2的泛型参数命名 | 扩展 | — | 按约束和出现位置识别角色。键值等业务含义需复核。 | **项目自定义**　泛型角色与字母的对应关系取决于团队约定。 | **放宽**　表 2 的字母宜作为示例。多个错误类型或生命周期并存时，允许用语义名称消除歧义，并与表 1 对齐。 |
| 6.4 | 3 | 转换方法的所有权语义 | 部分 | `wrong_self_convention` | 只能识别部分接收者约定。另查返回类型和表3的`Copy`条件。 | **已有 PR**　转换方法返回类型检查 [#17923](https://github.com/rust-lang/rust-clippy/pull/17923) 开放，[#17818](https://github.com/rust-lang/rust-clippy/pull/17818)、[#17878](https://github.com/rust-lang/rust-clippy/pull/17878) 已关闭。 | **澄清**　表 3 应说明 Copy 修饰哪个类型。第 3 页正例 1 返回静态字符串，不能据此说明结果借自接收者。第 5 页反例 2 实际声明了可变变量。 |

<a id="section-7"></a>

### 7　格式与注释

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 7.1 | 5 | 统一排版 | 扩展 | — | 用`rustfmt`检查，根目录显式设`max_width`、`hard_tabs`和`tab_spaces`。行宽通常取100，逻辑分段仍需人看。 | — | **放宽**　将排版基线绑定到约定的 rustfmt 版本和配置，为长字面量、URL 与生成代码保留例外。 |
| 7.2 | 5 | 注释与`unsafe`块说明 | 部分 | `undocumented_unsafe_blocks` | 统一使用 `// SAFETY:` 并写出依据。注释同步、语言和准确性另审。 | — | **澄清**　将安全说明的重点放在操作依赖哪些条件、为何成立。块前示例统一用 `// SAFETY:`，与 API 的文档标题分开。 |
| 7.3 | 6 | 公开接口文档 | 部分 | rustc `missing_docs`、`missing_safety_doc`、`missing_errors_doc`、`missing_panics_doc` | 能检查章节缺失，不能推导全部间接`panic`或保证说明正确。 | — | **勘误**　第 6 页 `divide` 漏写最小整数除以 −1 的溢出条件。注释的形参与正文统一为 `x`、`y`。[除法溢出](https://doc.rust-lang.org/reference/expressions/operator-expr.html) |
| 7.4 | 6 | 文件头信息 | 扩展 | — | 用源码检查脚本按项目模板检查。此条为“宜”。 | — | **放宽**　作者和日期可由版本控制追溯，文件头宜保留许可、用途及无法从历史推断的约束。 |

<a id="section-8"></a>

### 8　数据类型

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 8.1.1 | 6 | 内部可变常量 | 直接 | `declare_interior_mutable_const`、`borrow_interior_mutable_const` | 前者查声明，后者补查对常量的借用。 | — | **澄清**　将注 2 的理由改为常量不保证共享同一存储。需要共享状态时应明示存储位置及同步方式。 |
| 8.1.2 | 7 | 标准库数值常量 | 部分 | `approx_constant` | 可查近似π等，不能普遍识别手写的整数上下界。 | — | **澄清**　仅当数值代表该数学常量或类型边界时才替换，避免将业务阈值 65535 误写成类型上限。 |
| 8.2 | 7 | 简化布尔条件与断言 | 直接 | `bool_comparison`、`bool_assert_comparison` | 覆盖常见的布尔字面量比较和断言。按“宜”提示。 | — | — |
| 8.3.1 | 7 | 安全数值转换 | 部分 | `cast_possible_truncation`、`cast_possible_wrap`、`cast_sign_loss`、`cast_precision_loss` | 类型层面的风险不等于具体数值有损。保留已证明无损的`as`。 | — | **勘误**　第 8 页正例 1 不应称 `From` 会自动处理溢出。它适用于不会失败的转换，可能失败时应显式检查并处理错误。[From 契约](https://doc.rust-lang.org/std/convert/trait.From.html) |
| 8.3.2 | 8 | 数值变量显式类型 | 部分 | `default_numeric_fallback` | 只筛查可能回退到默认类型的字面量。补查绑定和字面量后缀。 | — | **放宽**　显式写成 `i32` 仍会使示例中的最大值加一溢出。将类型标注与范围检查分开，允许类型已由上下文确定的绑定。 |
| 8.3.3 | 8 | 整数溢出处理 | 部分 | `arithmetic_side_effects` | 范围宽于整数库函数。需按业务选择`checked`、`saturating`、`wrapping`或`overflowing`。 | — | **勘误**　第 9 页将普通整数溢出与未定义行为混淆。按需要区分报错、饱和、回绕和返回溢出标记，另列不检查溢出的 unsafe 接口。[溢出语义](https://doc.rust-lang.org/reference/behavior-not-considered-unsafe.html) |
| 8.4.1 | 9 | 迭代器遍历 | 部分 | `needless_range_loop` | 识别部分以索引遍历的循环，不能覆盖任意循环边界。 | — | — |
| 8.4.2 | 9 | 下标与边界 | 部分 | `indexing_slicing`、`out_of_bounds_indexing` | 前者提示潜在风险，后者检查部分确定越界。允许已证明安全的下标。 | **已有 PR**　[#17837](https://github.com/rust-lang/rust-clippy/pull/17837) 正在处理 `match` 判断长度后的误报，范围不含所有 `if` 边界检查。 | **澄清**　明确写访问可用 `get_mut`，并将允许已证安全下标的条件移入正文，说明越界时的处理方式。 |
| 8.5 | 10 | 格式化递归 | 部分 | `recursive_format_impl` | 能抓住文中的`Display`递归，不保证发现跨函数间接递归。 | **优先 2**　[补查 `ToString::to_string(self)`](https://github.com/rust-lang/rust-clippy/blob/708603950e9233489b3a49e43d8ff4210ade8a23/clippy_lints/src/format_impl.rs#L151-L177) 递归。**候选**　扩展到 [其他格式化特型](https://github.com/rust-lang/rust-clippy/blob/708603950e9233489b3a49e43d8ff4210ade8a23/clippy_lints/src/format_impl.rs#L257-L278)，如 `LowerHex`、`Binary`。直接调用 `self.fmt()` 已有关闭的 [#8678](https://github.com/rust-lang/rust-clippy/pull/8678)。 | **澄清**　限定为对同一值无终止条件地回到相同格式化实现。递归格式化有终点的树节点应允许。 |
| 8.6 | 11 | 智能指针嵌套 | 部分 | `redundant_allocation`、`arc_with_non_send_sync`、`rc_mutex` | 对部分显式类型有效，局部变量推导出的`Rc<Box<_>>`可能漏报。 | **先讨论**　[Issue #9281](https://github.com/rust-lang/rust-clippy/issues/9281) 已关闭。扩展到局部推导表达式前，需明确哪些嵌套有实际用途。 | **勘误**　第 11 页的 `Rc<Box<T>>` 展示额外分配，未证明存在并发或可变性冲突。把性能建议与线程安全要求分开。 |

<a id="section-9"></a>

### 9　表达式与流程控制

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 9.1 | 11 | 合并判定与取值 | 部分 | `unnecessary_unwrap` | 可查`is_some`后再`unwrap`等写法，不能归纳所有两次访问。 | — | **勘误**　正例的 `ilet` 应写作 `let … else`。反例中不可变的局部值在检查后并未变化，问题是重复判断，无需推断会 panic。 |
| 9.2 | 11 | 循环和递归终止 | 部分 | rustc `unconditional_recursion`、`while_immutable_condition`、`infinite_loop` | 能筛出部分明显错误。分支绕过进度更新仍可能漏报。 | **先讨论**　聚焦 `continue` 跳过计数器更新的路径。其他分支可能改变退出条件，误报风险较高。 | **放宽**　允许常驻事件循环及有意不返回的函数。要求说明进展、退出或取消条件，避免要求所有路径最终返回。 |
| 9.3 | 12 | 运算符优先级 | 部分 | `precedence`、`precedence_bits`、rustc `ambiguous_negative_literals` | 可查移位混合算术及负数字面量的方法调用，未要求所有混合运算都有括号。 | — | — |

<a id="section-10"></a>

### 10　函数

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 10.1 | 12 | 大对象复制 | 部分 | `large_types_passed_by_value`、`needless_pass_by_value` | 需约定大小阈值，移动`String`不等于复制堆数据。 | — | **勘误**　第 13 页测得的是数组和引用的类型大小，无法据此推断实际复制量。区分移动、按位复制和堆数据克隆。[size_of_val](https://doc.rust-lang.org/std/mem/fn.size_of_val.html) |
| 10.2 | 13 | 失败语义与`Result` | 人工 | — | 需从接口契约识别失败，布尔值也可能只是谓词。 | — | **勘误**　第 13 页正例只处理除零，`i32::MIN / -1` 仍会 panic。可用 `checked_div`，再按接口约定映射错误。[checked_div](https://doc.rust-lang.org/std/primitive.i32.html#method.checked_div) |
| 10.3 | 14 | 关键结果和`must_use` | 部分 | `must_use_candidate`、rustc `unused_must_use` | 原文允许显式丢弃。上游新增 `must_use_without_reason`（标注 1.99），未纳入 1.98 配置。 | **候选**　[空字符串或纯空白原因](https://github.com/rust-lang/rust-clippy/blob/708603950e9233489b3a49e43d8ff4210ade8a23/clippy_lints/src/functions/must_use.rs#L221-L237)仍被放过，仅核对源码。缺少原因已由 [#16592](https://github.com/rust-lang/rust-clippy/pull/16592) 合并解决，[#16643](https://github.com/rust-lang/rust-clippy/pull/16643) 已关闭。缺少属性由开放的 [#16919](https://github.com/rust-lang/rust-clippy/pull/16919) 跟进。 | **澄清**　区分返回类型已有的使用提示与另加属性的必要性。用可识别的后果定义“关键信息”，说明何时允许显式丢弃。[must_use](https://doc.rust-lang.org/reference/attributes/diagnostics.html) |
| 10.4 | 15 | 外部函数显式`ABI` | 直接 | rustc `missing_abi` | 检查是否省略`ABI`，调用约定是否正确另查。 | — | **勘误**　第 15 页省略 ABI 时默认使用 C 调用约定。保留显式标注要求，把风险改为默认值与实际外部接口不匹配。[外部声明](https://doc.rust-lang.org/reference/items/external-blocks.html) |

<a id="section-11"></a>

### 11　泛型与特型

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 11.1 | 15 | 相等、排序与散列一致 | 部分 | `derived_hash_with_manual_eq`、`derive_ord_xor_partial_ord`、`non_canonical_partial_ord_impl` | 可查派生与手写混用等情况。手写实现的一致性宜补性质测试。 | — | **勘误**　第 15 页正例 1 只派生相等与散列，未实现排序。补上排序实现或删去排序结论。明确相等值必须同哈希，反向无需成立。[Hash 契约](https://doc.rust-lang.org/std/hash/trait.Hash.html) |
| 11.2 | 16 | 特型与方法的职责 | 人工 | — | 需评审抽象目的和使用场景。 | — | — |
| 11.3 | 16 | 特型默认实现的依赖 | 扩展 | — | 解析调用和关联项的定义来源，对照本特型、超特型和标准库。 | **项目自定义**　允许依赖哪些外部项取决于接口设计。 | **放宽**　允许默认方法调用必要的私有辅助函数及明确声明的依赖，重点约束未声明的前提和隐式副作用。 |
| 11.4 | 17 | 超特型的必要性 | 人工 | — | 需考虑对外契约和隐含要求，不能凭默认方法未调用就删除。 | — | — |
| 11.5 | 17 | 泛型约束的必要性 | 部分 | `trait_duplication_in_bounds`、`implied_bounds_in_impls` | 仅重复及部分隐含约束。未使用的独立`Debug`或`Clone`约束仍可能漏报。 | — | **安全**　第 17–18 页正例 2 从节点地址反推宿主。`Adapter` 约束本身不能保证偏移和宿主有效。改用无裸指针的例子，或说明由谁保证布局和存活期。[指针要求](https://doc.rust-lang.org/std/ptr/index.html) |
| 11.6 | 18 | `From`实现和`Into`约束 | 部分 | `from_over_into` | 检查直接实现`Into`，不检查所有泛型限定的转换方向。 | — | **勘误**　第 18 页反例把输入类型改成了输出类型，且 `T: From<&str>` 缺少显式生命周期。用相同输入、输出和调用点比较两种约束。[From 与 Into](https://doc.rust-lang.org/std/convert/trait.From.html) |

<a id="section-12"></a>

### 12　出错处理

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 12 | 19 | 显式处理可选值和错误 | 部分 | `unwrap_used`、`expect_used`、rustc `unused_must_use`、`unused_result_ok` | 可恢复错误和已证不失败场景需区分。允许不可继续执行的逻辑错误快速失败。 | — | **澄清**　明列 `?` 传播、模式匹配和组合子。可恢复错误无需强制就地处理，允许失败时终止的场合应写明前提。[错误传播](https://doc.rust-lang.org/std/result/index.html) |

<a id="section-13"></a>

### 13　模块

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 13 | 19 | 导入方式 | 部分 | `wildcard_imports`、`enum_glob_use` | 保留`prelude`例外，另查模块前缀、别名及常见类型。枚举导入也需复核。 | — | **放宽**　允许无歧义的具名导入。第 20 页反例应区分名称冲突导致的编译错误与可读性问题。 |

<a id="section-14"></a>

### 14　宏

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 14.1 | 21 | 过程宏私有标识符的作用域 | 扩展 | — | 检查展开结果并用名称冲突样例编译测试。 | — | **澄清**　区分表达式位置和生成模块级程序项的宏。独立代码块适用于前者，后者需另行避免名称冲突。 |
| 14.2 | 21 | 声明宏显式交互 | 人工 | — | 需区分预期的调用方依赖和意外捕获。 | — | — |
| 14.3 | 21 | 声明宏的可变标识符 | 扩展 | — | 对宏模板做参数与引用分析，动态适配意图需确认。 | — | **勘误**　第 23 页反例的 `T` 仅在 `wrap` 内有效，外部显式引用失败源于作用域。删除显式类型实参可由参数推断，无需一律参数化。[泛型作用域](https://doc.rust-lang.org/reference/items/generics.html) |
| 14.4 | 23 | 宏内外部路径 | 扩展 | — | 解析展开前的路径及其来源。`absolute_paths`方向不同，不能直接套用。 | **先讨论**　需区分宏有意引用调用方路径与意外捕获。 | **勘误**　Rust 2018 起，`::name` 从外部 crate 名称解析。依赖改名或调用方未引入依赖时仍会失败，不能承诺在任意上下文可用。[路径解析](https://doc.rust-lang.org/reference/paths.html) |
| 14.5 | 25 | 对外导出宏 | 扩展 | — | 用跨模块或跨`crate`测试确认预期导出，再查`macro_export`属性。 | — | **澄清**　区分包内跨模块复用与跨 crate 公开导出。前者可用受限可见性重导出，避免扩大公共 API。[宏作用域](https://doc.rust-lang.org/reference/macros-by-example.html) |
| 14.6 | 25 | 宏的导入与调用 | 部分 | `crate_in_macro_def` | 仅检查宏定义中`crate`和`$crate`的部分用法，不能抓全部裸调用或跨包导入。 | **优先 1**　[排除宏匹配部分的误报](https://github.com/rust-lang/rust-clippy/blob/708603950e9233489b3a49e43d8ff4210ade8a23/clippy_lints/src/crate_in_macro_def.rs#L55-L101)，自动替换会破坏匹配。**候选**　另评估展开部分的自动修复是否应降级，见 [Issue #12597](https://github.com/rust-lang/rust-clippy/issues/12597)。宏调用处的误报见 [Issue #15620](https://github.com/rust-lang/rust-clippy/issues/15620)。 | **勘误**　将 `$crate` 限于展开部分对定义方的引用，允许按路径跨包调用。第 26 页 `helper!` 可重复求值实参，应先绑定再比较。[宏卫生性](https://doc.rust-lang.org/reference/macros-by-example.html) |

<a id="section-15-1"></a>

### 15.1　`unsafe` 关键字

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 15.1.1 | 26 | `unsafe`的必要性 | 部分 | rustc `unused_unsafe` | 发现语法上多余的块，不能判定是否存在安全替代算法。 | — | **澄清**　注 2 应按具体契约说明何时需要 `unsafe trait`，避免把所有涉及裸指针的特型一概列为非安全特型。[unsafe 语义](https://doc.rust-lang.org/reference/unsafe-keyword.html) |
| 15.1.2 | 27 | 缩小`unsafe`范围 | 部分 | `multiple_unsafe_ops_per_block` | 多操作仅是线索。一个危险操作混入大量安全语句也可能漏报。 | — | **勘误**　第 27 页正例 1 对含内嵌 NUL 的输入会在 `CString::new(s).unwrap()` 处 panic。应传播错误或直接接收 `&CStr`。[CString](https://doc.rust-lang.org/std/ffi/struct.CString.html) |
| 15.1.3 | 28 | 函数的安全前置条件 | 部分 | `not_unsafe_ptr_arg_deref` | 关注公开安全函数中裸指针参数的使用，无法证明全部封装义务。 | — | **澄清**　明确哪些前提由调用者保证，列入函数级 `# Safety`。第 28 页应标明内部实现节选，函数体内的标题不能替代接口文档。[安全义务](https://doc.rust-lang.org/reference/unsafe-keyword.html) |
| 15.1.4 | 29 | 显式`unsafe`块 | 部分 | rustc `unsafe_op_in_unsafe_fn` | 结合编译错误覆盖语言认定的非安全操作。单独核对安全`FFI`声明和联合体字段写入等差异。 | — | **勘误**　第 30 页正例 4 的联合体字段普通赋值无需 unsafe，读取才需要。外部块中显式声明为 safe 的函数也可安全调用。分别说明语言要求与附加规范。[联合体](https://doc.rust-lang.org/reference/items/unions.html) |
| 15.1.5 | 31 | 绕过编译检查的动机 | 人工 | — | 评审为何需要`unsafe`、被替代的检查及其证明。 | — | **澄清**　将难以判断的主观动机改为可审查的要求，说明哪项约束改由程序员保证、依据是什么、覆盖哪些调用路径。 |
| 15.1.6 | 31 | 不可变引用转可变引用 | 部分 | rustc `invalid_reference_casting`、`mut_from_ref` | 识别部分转换和函数签名。另审指针来源、别名与`UnsafeCell`不变量。 | — | **澄清**　区分 `&T` 与 `*const T`。裸指针类型本身不能说明写权限，须核对来源与独占访问条件。`UnsafeCell` 也不允许多个活跃的可变引用互相别名。[别名约束](https://doc.rust-lang.org/std/cell/struct.UnsafeCell.html) |
| 15.1.7 | 31 | 宏隐藏`unsafe` | 部分 | `macro_metavars_in_unsafe` | 只检查部分元变量展开，另审宏自身的安全条件和调用方文档。 | — | **安全**　第 32 页反例不能承诺空指针解引用触发 panic。通过空指针读取 i32 属未定义行为。正例也应说明非空之外的有效性和对齐条件。[未定义行为](https://doc.rust-lang.org/reference/behavior-considered-undefined.html) |

<a id="section-15-2"></a>

### 15.2　外部函数接口

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 15.2.1 | 32 | 跨语言分配释放配对 | 人工 | — | 需要双方分配器和释放接口契约，单看`Rust`调用点不够。 | — | **安全**　第 32 页 `free_message` 不能仅凭非空就安全接管裸指针。应使用配套释放接口，并由调用者保证指针来自对应的 `into_raw`、长度未变且只回收一次。[CString::from_raw](https://doc.rust-lang.org/std/ffi/struct.CString.html#method.from_raw) |
| 15.2.2 | 33 | 外部返回值检查 | 扩展 | — | 根据绑定定义空值和错误码，分析检查是否在每条使用路径上生效。 | — | **安全**　第 33 页从非空指针直接构造 100 个元素的可变切片。须给出实际长度、初始化、对齐、独占访问及释放契约，不能只假设容量。[切片前提](https://doc.rust-lang.org/std/slice/fn.from_raw_parts_mut.html) |
| 15.2.3 | 34 | 外部资源的`RAII` | 人工 | — | 评审所有权转移、`Drop`和失败路径，借用句柄不应重复释放。 | — | **澄清**　第 34 页 `new_resource` 应说明是否可能返回无效句柄。若可能，构造时返回错误，仅对取得所有权的有效资源执行释放。 |
| 15.2.4 | 35 | `C`字符串传递 | 部分 | rustc `improper_ctypes`、rustc `improper_ctypes_definitions` | 可查不兼容的签名。传入裸指针后仍需确认`NUL`结尾、编码和存活期。 | — | **澄清**　将 NUL 终止要求限于 C 字符串接口。指针加长度的字节接口另行说明编码、长度单位和借用期限。[CStr](https://doc.rust-lang.org/std/ffi/struct.CStr.html) |
| 15.2.5 | 35 | 跨语言内存布局 | 部分 | rustc `improper_ctypes`、rustc `improper_ctypes_definitions`、`repr_packed_without_abi` | 另做目标平台双端大小、对齐和字段偏移测试。 | — | **勘误**　第 36–37 页的外部块按 Rust 2024 应写 `unsafe extern`。注明偏移示例的目标 ABI，紧凑布局仍须处理未对齐访问及字节序。[外部块](https://doc.rust-lang.org/reference/items/external-blocks.html) |
| 15.2.6 | 37 | 不可重入函数 | 部分 | `disallowed_methods` | 必须按实际绑定配置路径。自声明或重命名的外部符号需另查。 | — | **澄清**　区分可重入、线程安全和异步信号安全。函数清单按平台及运行环境标注，删去替代后不会产生任何多线程风险的承诺。 |
| 15.2.7 | 38 | 缓冲区边界 | 部分 | `disallowed_methods` | 配置后只能列出风险调用。原文允许已校验的调用，需复核长度与容量。 | — | **安全**　第 39 页 `ffi_memcpy_with_check` 作为安全函数无法验证裸指针和容量。改接收 `&CStr` 和可写切片，或将接口标为 unsafe 并明确源可读、目标可写且两区间不重叠。[复制契约](https://doc.rust-lang.org/std/ptr/fn.copy_nonoverlapping.html) |

<a id="section-15-3"></a>

### 15.3　并发与并行

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 15.3.1 | 41 | 全局可变状态 | 部分 | rustc `static_mut_refs` | 检查对`static mut`的引用，不能覆盖直接读写或验证同步策略。 | **已有 PR**　[#16646](https://github.com/rust-lang/rust-clippy/pull/16646) 正在添加 `static_mut_vars` 检查。 | **澄清**　用“需要全局可变状态”替代“使用可变静态变量”。正例的绑定是不可变的 `static`，通过原子操作更新内部状态。[Rust 2024](https://doc.rust-lang.org/edition-guide/rust-2024/static-mut-references.html) |
| 15.3.2 | 41 | 手写`Send`与`Sync` | 部分 | `non_send_fields_in_send_ty` | 可筛查部分`Send`实现，不能证明`Sync`和跨线程访问正确。 | — | **勘误**　分别规定 `Send` 的跨线程转移与 `Sync` 的共享引用安全。第 42 页的 `Cell<usize>` 可转移但不能直接跨线程共享。[Sync 契约](https://doc.rust-lang.org/std/marker/trait.Sync.html) |
| 15.3.3 | 42 | 异步中的阻塞调用 | 部分 | `disallowed_methods` | 全局路径列表会同时命中同步代码。精确判断需感知异步上下文和阻塞隔离。 | **已有 PR**　[#11578](https://github.com/rust-lang/rust-clippy/pull/11578)、[#9857](https://github.com/rust-lang/rust-clippy/pull/9857) 均已关闭且未合并，暂不重复提交。 | **澄清**　明确约束对象是执行异步任务的工作线程。允许把阻塞调用隔离到专用线程或阻塞任务池。 |
| 15.3.4 | 43 | 共享标量的原子类型 | 部分 | `mutex_atomic`、`mutex_integer` | 可提示部分`Mutex`包装，仍需核对目标平台、内存序及复合不变量。 | **先讨论**　[补查 Arc 内的 Mutex 构造](https://github.com/rust-lang/rust-clippy/blob/708603950e9233489b3a49e43d8ff4210ade8a23/clippy_lints/src/mutex_atomic.rs#L94-L116)。需考虑 [Issue #1516](https://github.com/rust-lang/rust-clippy/issues/1516) 的条件变量场景与 [Issue #4295](https://github.com/rust-lang/rust-clippy/issues/4295) 的语义争议。[#15632](https://github.com/rust-lang/rust-clippy/pull/15632) 已调整检查范围，[#16180](https://github.com/rust-lang/rust-clippy/pull/16180) 针对 `RwLock`。 | **放宽**　第 41 页用 `Mutex<usize>` 作线程安全正例，第 43 页将同类方案列为反例。建议仅对独立标量优先采用可用的原子类型，保留条件变量和复合状态所需的锁。[Condvar](https://doc.rust-lang.org/std/sync/struct.Condvar.html) |

<a id="section-15-4"></a>

### 15.4　内存与指针

| 规则 | 页 | 检查目标 | 评价 | 现有检查 | 边界与补充做法 | Clippy 上游贡献 | 条文与示例修订建议 |
|---|---:|---|---|---|---|---|---|
| 15.4.1 | 44 | 分配参数与结果校验 | 扩展 | — | 按分配`API`跟踪输入来源、上限、大小运算和失败分支。 | — | **勘误**　第 44 页限制的是请求长度，`try_reserve` 可能多分配，不能保证实际分配量不超过 1 MiB。应明确超限时拒绝还是截断，并告知调用者。[预留容量](https://doc.rust-lang.org/std/vec/struct.Vec.html#method.try_reserve) |
| 15.4.2 | 46 | 指针有效性 | 部分 | rustc `dangling_pointers_from_locals`、rustc `dangling_pointers_from_temporaries`、`uninit_assumed_init`、`uninit_vec` | 可筛出部分悬垂和未初始化模式，另审生命周期、对齐和释放后访问。 | — | **勘误**　第 47 页正例 3 对 `isize::MIN` 直接取负会溢出，改用 `offset.unsigned_abs()` 再做受检减法。正例 2 的置空操作只改变当前指针变量。[unsigned_abs](https://doc.rust-lang.org/std/primitive.isize.html#method.unsigned_abs) |
| 15.4.3 | 48 | 内存`RAII` | 部分 | `mem_forget` | 仅覆盖主动遗忘部分有析构逻辑的值。不能证明分配释放配对或无泄漏。 | — | **安全**　第 48 页 `consume_raw` 仅检查非空就调用 `Box::from_raw`。优先直接接收 Box，或明确要求兼容的分配器、布局、有效值和唯一所有权。[Box::from_raw](https://doc.rust-lang.org/std/boxed/struct.Box.html#method.from_raw) |
| 15.4.4 | 49 | 敏感数据清理 | 人工 | — | 需先定义敏感类型和副本范围，再核验清理机制与各退出路径。 | **项目自定义**　敏感类型和需要清理的副本依赖业务定义。 | **安全**　第 50 页反例 1 释放后再构造切片属于未定义行为，不能用来验证残留。应在分配仍有效时验证清理，并说明清零单个缓冲区不能覆盖历史副本。[清理边界](https://docs.rs/zeroize/latest/zeroize/) |
