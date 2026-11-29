// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

interface IParReservas {
    function getReserves() external view returns (uint112 r0, uint112 r1, uint32 atualizadoEm);
}

/// @notice Exemplo mínimo do padrão frágil: preço instantâneo de uma pool, sem checagem.
/// Este contrato só ilustra o padrão. Não é um passo a passo de ataque.
contract PrecoDaPool {
    IParReservas public par;

    constructor(address par_) {
        par = IParReservas(par_);
    }

    function precoDoToken() public view returns (uint256) {
        (uint112 r0, uint112 r1, ) = par.getReserves();
        return (uint256(r1) * 1e18) / uint256(r0);
    }
}
