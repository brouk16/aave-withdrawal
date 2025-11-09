// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../lib/drosera-contracts/interfaces/ITrap.sol";

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
}

contract AaveWithdrawalTrap is ITrap {
    // Aave contract to monitor (the address you provided)
    address public constant AAVE_CONTRACT = 0xd01607c3C5eCABa394D8be377a08590149325722;

    // WETH token (mainnet standard)
    address public constant WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;

    // collect() reads on-chain balance of WETH at the Aave contract
    function collect() external view override returns (bytes memory) {
        uint256 bal = IERC20(WETH).balanceOf(AAVE_CONTRACT);
        return abi.encode(bal);
    }

    // shouldRespond is pure and deterministic — it only inspects provided data array.
    // Trigger when previousBalance - latestBalance >= 5 ether (i.e., a withdrawal >= 5 ETH).
    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        if (data.length == 0) {
            return (false, abi.encode(uint256(0)));
        }

        uint256 latest = abi.decode(data[data.length - 1], (uint256));
        uint256 previous = data.length > 1 ? abi.decode(data[data.length - 2], (uint256)) : latest;

        // If balance decreased by at least 5 ETH, trigger.
        if (previous >= latest) {
            uint256 diff = previous - latest;
            if (diff >= 5 ether) {
                return (true, abi.encode(diff));
            }
        }

        return (false, abi.encode(uint256(0)));
    }
}
