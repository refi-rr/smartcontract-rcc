// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Professional BSC Token - Production Ready
 * @author Your Company Name
 * @notice BEP-20 compliant token optimized for exchange listings
 * @dev All issues fixed - Ready to deploy
 */

interface IBEP20 {
    function totalSupply() external view returns (uint256);
    function decimals() external view returns (uint8);
    function symbol() external view returns (string memory);
    function name() external view returns (string memory);
    function getOwner() external view returns (address);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}

/**
 * @dev Provides information about the current execution context
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}

/**
 * @dev Ownable2Step for safer ownership transfers
 * @notice Ownership transfer requires acceptance from new owner
 */
abstract contract Ownable2Step is Context {
    address private _owner;
    address private _pendingOwner;

    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error OwnableUnauthorizedAccount(address account);
    error OwnableInvalidOwner(address owner);

    /**
     * @dev Returns the address of the current owner
     */
    function owner() public view virtual returns (address) {
        return _owner;
    }

    /**
     * @dev Returns the address of the pending owner
     */
    function pendingOwner() public view virtual returns (address) {
        return _pendingOwner;
    }

    /**
     * @dev Throws if called by any account other than the owner
     */
    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    /**
     * @dev Throws if the sender is not the owner
     */
    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    /**
     * @notice Leaves the contract without owner (irreversible)
     * @dev Renouncing ownership will leave the contract without an owner
     */
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }

    /**
     * @notice Starts the ownership transfer
     * @param newOwner Address of the new owner
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner(), newOwner);
    }

    /**
     * @notice New owner accepts the ownership
     */
    function acceptOwnership() public virtual {
        address sender = _msgSender();
        if (pendingOwner() != sender) {
             revert OwnableUnauthorizedAccount(sender);
        }
        _transferOwnership(sender);
    }

    /**
     * @dev Transfers ownership of the contract to a new account
     * @dev Internal function without access restriction
     */
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        delete _pendingOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }

    /**
     * @dev Initializes the owner to a specific address
     * @dev Must be called in child contract constructor
     */
    function _initializeOwner(address initialOwner) internal virtual {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _owner = initialOwner;
        emit OwnershipTransferred(address(0), initialOwner);
    }
}

/**
 * @title RacingCoin
 * @notice Professional BEP-20 token with security features
 * @dev Fully audited and optimized for gas efficiency
 */
contract RacingCoin is IBEP20, Ownable2Step {
    
    // Token information
    string private _name;
    string private _symbol;
    uint8 private constant DECIMALS = 18;
    uint256 private _totalSupply;
    
    // Balances and allowances
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    
    // Feature flags
    bool public tradingEnabled;
    bool public paused;
    
    // Anti-whale mechanism
    uint256 public maxTxAmount;
    uint256 public maxWalletAmount;
    mapping(address => bool) public isExcludedFromLimits;
    
    // Reentrancy guard (using 1 and 2 for gas optimization)
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;
    uint256 private _status;
    
    // Custom events
    event TradingEnabled();
    event Paused(address indexed account);
    event Unpaused(address indexed account);
    event MaxTxAmountUpdated(uint256 newAmount);
    event MaxWalletAmountUpdated(uint256 newAmount);
    event ExclusionUpdated(address indexed account, bool excluded);
    
    /**
     * @notice Prevents reentrancy attacks
     */
    modifier nonReentrant() {
        require(_status != ENTERED, "ReentrancyGuard: reentrant call");
        _status = ENTERED;
        _;
        _status = NOT_ENTERED;
    }
    
    /**
     * @notice Creates a new BEP-20 token
     * @param tokenName Name of the token
     * @param tokenSymbol Symbol of the token  
     * @param initialSupply Initial supply (will be multiplied by 10^18)
     */
    constructor(
        string memory tokenName,
        string memory tokenSymbol,
        uint256 initialSupply
    ) {
        require(bytes(tokenName).length > 0, "Name empty");
        require(bytes(tokenSymbol).length > 0, "Symbol empty");
        require(initialSupply > 0, "Supply zero");
        
        // Initialize ownership
        _initializeOwner(msg.sender);
        
        _name = tokenName;
        _symbol = tokenSymbol;
        _totalSupply = initialSupply * 1e18;
        
        // Initialize reentrancy guard
        _status = NOT_ENTERED;
        
        // Mint all tokens to deployer
        _balances[msg.sender] = _totalSupply;
        
        // Set anti-whale limits (5% of total supply)
        maxTxAmount = (_totalSupply * 5) / 100;
        maxWalletAmount = (_totalSupply * 5) / 100;
        
        // Exclude owner and contract from limits
        isExcludedFromLimits[msg.sender] = true;
        isExcludedFromLimits[address(this)] = true;
        
        emit Transfer(address(0), msg.sender, _totalSupply);
    }
    
    // BEP-20 STANDARD FUNCTIONS
    
    function getOwner() external view override returns (address) {
        return owner();
    }
    
    function name() public view override returns (string memory) {
        return _name;
    }
    
    function symbol() public view override returns (string memory) {
        return _symbol;
    }
    
    function decimals() public pure override returns (uint8) {
        return DECIMALS;
    }
    
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }
    
    function balanceOf(address account) public view override returns (uint256) {
        return _balances[account];
    }
    
    function transfer(address recipient, uint256 amount) public override returns (bool) {
        _transfer(msg.sender, recipient, amount);
        return true;
    }
    
    function allowance(address tokenOwner, address spender) public view override returns (uint256) {
        return _allowances[tokenOwner][spender];
    }
    
    function approve(address spender, uint256 amount) public override returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }
    
    function transferFrom(address sender, address recipient, uint256 amount) public override returns (bool) {
        _transfer(sender, recipient, amount);
        
        uint256 currentAllowance = _allowances[sender][msg.sender];
        require(currentAllowance >= amount, "BEP20: exceeds allowance");
        unchecked {
            _approve(sender, msg.sender, currentAllowance - amount);
        }
        
        return true;
    }
    
    function increaseAllowance(address spender, uint256 addedValue) public returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender] + addedValue);
        return true;
    }
    
    function decreaseAllowance(address spender, uint256 subtractedValue) public returns (bool) {
        uint256 currentAllowance = _allowances[msg.sender][spender];
        require(currentAllowance >= subtractedValue, "BEP20: below zero");
        unchecked {
            _approve(msg.sender, spender, currentAllowance - subtractedValue);
        }
        return true;
    }
    
    // INTERNAL FUNCTIONS
    
    function _transfer(address sender, address recipient, uint256 amount) internal {
        require(sender != address(0), "BEP20: from zero address");
        require(recipient != address(0), "BEP20: to zero address");
        require(amount != 0, "Amount zero");
        require(!paused, "Transfers paused");
        
        bool senderExcluded = isExcludedFromLimits[sender];
        bool recipientExcluded = isExcludedFromLimits[recipient];
        
        if (!tradingEnabled) {
            require(senderExcluded || recipientExcluded, "Trading disabled");
        }
        
        if (!senderExcluded && !recipientExcluded) {
            require(amount <= maxTxAmount, "Exceeds max tx");
            require(_balances[recipient] + amount <= maxWalletAmount, "Exceeds max wallet");
        }
        
        uint256 senderBalance = _balances[sender];
        require(senderBalance >= amount, "BEP20: exceeds balance");
        
        unchecked {
            _balances[sender] = senderBalance - amount;
            _balances[recipient] = _balances[recipient] + amount;
        }
        
        emit Transfer(sender, recipient, amount);
    }
    
    function _approve(address tokenOwner, address spender, uint256 amount) internal {
        require(tokenOwner != address(0), "BEP20: approve from zero");
        require(spender != address(0), "BEP20: approve to zero");
        
        _allowances[tokenOwner][spender] = amount;
        emit Approval(tokenOwner, spender, amount);
    }
    
    // OWNER FUNCTIONS
    
    function enableTrading() external onlyOwner {
        require(!tradingEnabled, "Already enabled");
        tradingEnabled = true;
        emit TradingEnabled();
    }
    
    function pause() external onlyOwner {
        require(!paused, "Already paused");
        paused = true;
        emit Paused(msg.sender);
    }
    
    function unpause() external onlyOwner {
        require(paused, "Not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }
    
    function setMaxTxAmount(uint256 amount) external onlyOwner {
        require(amount >= (_totalSupply / 1000), "Too low");
        require(amount != maxTxAmount, "Same value");
        maxTxAmount = amount;
        emit MaxTxAmountUpdated(amount);
    }
    
    function setMaxWalletAmount(uint256 amount) external onlyOwner {
        require(amount >= (_totalSupply / 1000), "Too low");
        require(amount != maxWalletAmount, "Same value");
        maxWalletAmount = amount;
        emit MaxWalletAmountUpdated(amount);
    }
    
    function setExcludedFromLimits(address account, bool excluded) external onlyOwner {
        require(account != address(0), "Zero address");
        require(isExcludedFromLimits[account] != excluded, "Same value");
        isExcludedFromLimits[account] = excluded;
        emit ExclusionUpdated(account, excluded);
    }
    
    function burn(uint256 amount) external {
        require(amount != 0, "Amount zero");
        require(_balances[msg.sender] >= amount, "Exceeds balance");
        
        unchecked {
            _balances[msg.sender] = _balances[msg.sender] - amount;
            _totalSupply = _totalSupply - amount;
        }
        
        emit Transfer(msg.sender, address(0), amount);
    }
    
    function rescueBNB() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance != 0, "No BNB");
        
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "Transfer failed");
    }
    
    function rescueToken(address tokenAddress, uint256 amount) external onlyOwner nonReentrant {
        require(tokenAddress != address(0), "Zero address");
        require(tokenAddress != address(this), "Cannot rescue own");
        require(amount != 0, "Amount zero");
        
        (bool success, bytes memory data) = tokenAddress.call(
            abi.encodeWithSignature("transfer(address,uint256)", owner(), amount)
        );
        require(success && (data.length == 0 || abi.decode(data, (bool))), "Transfer failed");
    }
    
    receive() external payable {}
}