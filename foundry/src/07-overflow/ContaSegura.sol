// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {SafeCast} from "@openzeppelin/contracts/utils/math/SafeCast.sol";

/// @title Conta com aritmética checada do Solidity 0.8 e SafeCast nos downcasts
contract ContaSegura {
    using SafeCast for uint256;

    mapping(address => uint256) public saldos;

    function depositar() external payable {
        saldos[msg.sender] += msg.value; // reverte se estourar (raro em uint256)
    }

    function sacar(uint256 valor) external {
        require(saldos[msg.sender] >= valor, "saldo insuficiente");
        saldos[msg.sender] -= valor; // reverte em underflow
        (bool ok, ) = payable(msg.sender).call{value: valor}("");
        require(ok, "envio falhou");
    }

    function somar(uint256 a, uint256 b) external pure returns (uint256) {
        return a + b; // aritmética checada do 0.8: reverte se estourar
    }

    function paraUint128(uint256 valor) external pure returns (uint128) {
        return valor.toUint128(); // reverte se o valor não couber em uint128
    }

    function somaNoLaco(uint256 vezes) external pure returns (uint256 total) {
        require(vezes <= 100, "limite");
        // Aqui o teto do laço torna o overflow impossível; unchecked só nesse caso limitado.
        unchecked {
            for (uint256 i = 0; i < vezes; ++i) {
                total += 1;
            }
        }
    }
}
