// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

/// @notice Exemplo mínimo do padrão frágil: unchecked em valor vindo de fora, sem limite.
/// Este contrato só ilustra o padrão. Não é um passo a passo de ataque.
/// (No Solidity antigo, < 0.8, o mesmo risco existia em toda subtração, mesmo sem unchecked.)
contract ContaFragil {
    mapping(address => uint256) public saldos;

    function depositar() external payable {
        saldos[msg.sender] += msg.value;
    }

    function diminuir(uint256 input) public {
        unchecked {
            saldos[msg.sender] -= input;
        }
    }
}
