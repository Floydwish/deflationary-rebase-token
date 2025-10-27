// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";

/**
 * @title DeflationaryToken
 * @notice 通缩型 Rebase Token
 * 
 * 核心机制：
 * - 初始总供应量：100,000,000 (1亿)
 * - 每年递减率：1%
 * - 总供应量改变，但用户余额保持比例不变
 */
contract DeflationaryToken is IERC20, IERC20Metadata {
    
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    
    // 总份额（永远不减少）
    uint256 private _totalShares;
    
    // 每个用户持有的份额
    mapping(address => uint256) private _shares;
    
    // 当前的总供应量（会通缩）
    uint256 private _totalSupply;
    
    // 授权额度
    mapping(address => mapping(address => uint256)) private _allowances;
    
    // Rebase 事件
    event Rebase(uint256 oldTotalSupply, uint256 newTotalSupply, uint256 rebaseTime);
    
    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        
        // 初始总供应量：1亿
        _totalSupply = 100_000_000 * 10**decimals;
        
        // 将总供应量存储为初始份额
        _totalShares = _totalSupply;
    }
    
    /**
     * @notice 铸造代币
     */
    function mint(address to, uint256 amount) external {
        // 检查 to 地址不能为 0
        require(to != address(0), "DeflationaryToken: mint to zero address");
        
        uint256 shares;
        
        if (_totalSupply == 0) {
            // 第一次铸造，份额等于金额
            shares = amount;
        } else {
            // 计算需要创建多少份额：保持比例一致
            shares = amount * _totalShares / _totalSupply;
            require(shares > 0, "DeflationaryToken: shares too small");
        }
        
        // 更新总供应量
        _totalSupply += amount;
        
        // 更新份额
        _totalShares += shares;
        _shares[to] += shares;
        
        emit Transfer(address(0), to, amount);
    }
    
    /**
     * @notice 执行 Rebase（通缩）
     * @param targetSupply 目标供应量
     */
    function rebase(uint256 targetSupply) external {
        require(targetSupply <= _totalSupply, "DeflationaryToken: target must be less than current");
        
        uint256 oldSupply = _totalSupply;
        _totalSupply = targetSupply;
        
        emit Rebase(oldSupply, targetSupply, block.timestamp);
        emit Transfer(address(0), address(0), oldSupply - targetSupply);
    }
    
    /**
     * @notice 按年度衰减执行 rebase（每年递减 1%）
     */
    function annualDeflation() external {
        // 计算新供应量：当前供应量 * 99%
        uint256 newSupply = _totalSupply * 99 / 100;
        
        require(newSupply <= _totalSupply, "DeflationaryToken: target must be less than current");
        
        uint256 oldSupply = _totalSupply;
        _totalSupply = newSupply;
        
        emit Rebase(oldSupply, newSupply, block.timestamp);
        emit Transfer(address(0), address(0), oldSupply - newSupply);
    }
    
    /**
     * @notice 将份额转换为金额
     */
    function _sharesToAmount(uint256 shares) internal view returns (uint256) {
        if (_totalShares == 0) {
            return 0;
        }
        return shares * _totalSupply / _totalShares;
    }
    
    /**
     * @notice 获取用户余额（显示通缩后的金额）
     */
    function balanceOf(address account) public view override returns (uint256) {
        return _sharesToAmount(_shares[account]);
    }
    
    /**
     * @notice 获取当前总供应量（通缩后）
     */
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }
    
    /**
     * @notice 获取总份额（不变）
     */
    function totalShares() public view returns (uint256) {
        return _totalShares;
    }
    
    /**
     * @notice 获取用户的份额
     */
    function sharesOf(address account) public view returns (uint256) {
        return _shares[account];
    }
    
    function transfer(address to, uint256 amount) public override returns (bool) {
        address owner = msg.sender;
        _transfer(owner, to, amount);
        return true;
    }
    
    function transferFrom(address from, address to, uint256 amount) public override returns (bool) {
        address spender = msg.sender;
        _spendAllowance(from, spender, amount);
        _transfer(from, to, amount);
        return true;
    }
    
    function approve(address spender, uint256 amount) public override returns (bool) {
        address owner = msg.sender;
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
        return true;
    }
    
    function allowance(address owner, address spender) public view override returns (uint256) {
        return _allowances[owner][spender];
    }
    
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "DeflationaryToken: transfer from zero address");
        require(to != address(0), "DeflationaryToken: transfer to zero address");
        
        // 转换金额为份额
        uint256 shares = amount * _totalShares / _totalSupply;
        require(shares > 0, "DeflationaryToken: shares too small");
        require(_shares[from] >= shares, "DeflationaryToken: insufficient balance");
        
        _shares[from] -= shares;
        _shares[to] += shares;
        
        emit Transfer(from, to, amount);
    }
    
    function _spendAllowance(address owner, address spender, uint256 amount) internal {
        uint256 currentAllowance = allowance(owner, spender);
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= amount, "DeflationaryToken: insufficient allowance");
            unchecked {
                _allowances[owner][spender] = currentAllowance - amount;
            }
        }
    }
}
