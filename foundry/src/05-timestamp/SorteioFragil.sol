// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

/// @notice Exemplo mínimo do padrão frágil: relógio do bloco usado como aleatório e como segundo exato.
/// Este contrato só ilustra o padrão. Não é um passo a passo de ataque.
contract SorteioFragil {
    uint256 public fimDoPrazo;

    constructor(uint256 duracao) {
        fimDoPrazo = block.timestamp + duracao;
    }

    // Padrão frágil: o relógio do bloco não é fonte de aleatoriedade.
    function numeroSorteado() public view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao)));
    }

    // Padrão frágil: igualdade exata no segundo, sem folga.
    function soNoSegundoExato() public view returns (bool) {
        return block.timestamp == fimDoPrazo;
    }
}
