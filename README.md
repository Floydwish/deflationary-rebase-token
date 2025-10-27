# Deflationary Rebase Token

一个基于 Rebase 机制的通缩型 ERC-20 代币实现。

## 项目简介

本项目实现了一个通缩型的 Rebase Token，具有以下特性：

- **初始供应量**：100,000,000 (1亿) 代币
- **通缩机制**：每年递减 1%
- **Rebase 实现**：总供应量改变，用户持仓比例保持不变

## 核心原理

### Rebase Token 机制

Rebase Token 使用"份额(Share)"系统来实现供应量的变化：

1. **份额系统**：
   - `_totalShares`：总份额（永久不变）
   - `_totalSupply`：当前总供应量（会通缩）
   - `_shares[user]`：用户持有的份额

2. **余额计算**：
   ```
   用户余额 = (用户份额 / 总份额) × 当前总供应量
   ```

3. **通缩效果**：
   - 当 `_totalSupply` 减少时（通缩）
   - 用户份额保持不变
   - 用户余额按比例减少
   - 用户持仓比例保持不变

### 数学原理

假设 Alice 持有 1000 代币，总供应量是 100,000 代币：

**通缩前：**
- Alice 份额：1000
- 总份额：100,000
- Alice 余额：1000 代币
- 占比：1%

**通缩 50% 后：**
- Alice 份额：1000（不变）
- 总份额：100,000（不变）
- 总供应量：50,000（减半）
- Alice 余额：1000 × 50,000 / 100,000 = 500 代币
- 占比：500 / 50,000 = 1%（不变）

## 项目结构

```
deflationary-rebase/
├── src/
│   └── DeflationaryToken.sol    # 主合约
├── test/
│   └── DeflationaryToken.t.sol  # 测试文件
├── foundry.toml                  # Foundry 配置
└── README.md                     # 项目说明
```

## 安装与运行

### 前置要求

- Foundry (forge, cast, anvil)
- Solidity 0.8.20+

### 安装依赖

```bash
cd deflationary-rebase
forge install OpenZeppelin/openzeppelin-contracts
```

### 编译合约

```bash
forge build
```

### 运行测试

```bash
# 运行所有测试
forge test

# 显示详细输出
forge test -vv

# 显示最详细输出
forge test -vvv
```

## 主要功能

### 1. 铸造代币 (mint)

```solidity
function mint(address to, uint256 amount) external;
```

为用户铸造指定数量的代币。

### 2. 执行 Rebase (rebase)

```solidity
function rebase(uint256 targetSupply) external;
```

将总供应量调整到目标值。

### 3. 年度通缩 (annualDeflation)

```solidity
function annualDeflation() external;
```

每年递减 1%（总供应量 × 99%）。

### 4. 查看功能

```solidity
function balanceOf(address account) public view returns (uint256);
function totalSupply() public view returns (uint256);
function totalShares() public view returns (uint256);
function sharesOf(address account) public view returns (uint256);
```

## 测试用例

项目包含以下测试用例：

1. ✅ **test_InitialSupply** - 验证初始供应量
2. ✅ **test_Mint** - 测试铸造功能
3. ✅ **test_Rebase_HalvesBalance** - 测试 Rebase 后余额减半
4. ✅ **test_AnnualDeflation** - 测试年度通缩机制
5. ✅ **test_MultipleYears** - 测试多年通缩效果
6. ✅ **test_TransferAfterRebase** - 测试通缩后转账
7. ✅ **test_ProportionalOwnership** - 验证持仓比例不变
8. ✅ **test_SharesMechanism** - 验证份额机制

## 运行测试示例

```bash
# 运行所有测试
forge test

# 运行特定测试
forge test --match-test test_AnnualDeflation -vv

# 显示控制台输出
forge test -vvv
```

## 关键测试结果

### 年度通缩测试

```
年度通缩前:
  Alice 余额: 1000000000000000000000
  Bob 余额: 1000000000000000000000
  总供应量: 102000000000000000000000

年度通缩后:
  Alice 余额: 990000000000000000000
  Bob 余额: 990000000000000000000
  总供应量: 100980000000000000000000
```

### 多年通缩测试

```
=== 多年通缩测试 ===
Year 0 余额: 1000000000000000000000
Year 1 余额: 990000000000000000000
Year 2 余额: 980100000000000000000
Year 3 余额: 970299000000000000000
预期余额: 970299000000000000000
实际余额: 970299000000000000000
```

## 注意事项

1. **通缩时机**：在实际应用中，`annualDeflation()` 应该由预言机或链下服务定期调用
2. **权限控制**：应该添加权限控制，只有授权地址可以调用 `rebase()` 和 `annualDeflation()`
3. **精度问题**：由于整数除法，可能存在极小的精度损失
4. **Gas 优化**：可以考虑使用 immutable 变量优化 gas

## 许可证

MIT License

## 参考
- [OpenZeppelin Contracts](https://github.com/OpenZeppelin/openzeppelin-contracts)
