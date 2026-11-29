// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

/// @notice Exemplo mínimo do padrão frágil: mint sem teto, freeze imediato e chamada genérica.
/// Este contrato só ilustra o padrão. Não é um passo a passo de ataque.
contract TokenSemTrava {
    address public owner;
    mapping(address => uint256) public saldos;
    mapping(address => bool) public congelada;
    uint256 public total;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "nao e o dono");
        _;
    }

    // Mint sem teto de emissão.
    function mint(address para, uint256 valor) external onlyOwner {
        saldos[para] += valor;
        total += valor;
    }

    // Freeze imediato, sem espera e sem evento.
    function freeze(address conta) external onlyOwner {
        congelada[conta] = true;
    }

    // Chamada genérica com alvo e dados livres (adminCall).
    function adminCall(address alvo, bytes calldata dados) external onlyOwner {
        (bool ok, ) = alvo.call(dados);
        require(ok, "chamada falhou");
    }
}
