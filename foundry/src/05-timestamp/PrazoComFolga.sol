// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

/// @title Prazo com tolerância; sem uso do relógio do bloco para sorteio
contract PrazoComFolga {
    uint256 public constant FOLGA = 2 minutes;
    uint256 public immutable fimDoPrazo;
    address public immutable dono;
    bool public reivindicado;

    constructor(uint256 duracao, address dono_) {
        require(duracao > FOLGA, "duracao curta");
        require(dono_ != address(0), "endereco invalido");
        fimDoPrazo = block.timestamp + duracao;
        dono = dono_;
    }

    function prazoAindaVale() public view returns (bool) {
        // Aceita uma pequena variação do relógio do bloco e não abre o prazo cedo demais.
        return block.timestamp + FOLGA < fimDoPrazo;
    }

    function depoisDoPrazo() public view returns (bool) {
        return block.timestamp > fimDoPrazo;
    }

    function reivindicar() external {
        require(msg.sender == dono, "nao autorizado");
        require(block.timestamp > fimDoPrazo, "ainda no prazo");
        require(!reivindicado, "ja reivindicado");
        reivindicado = true;
    }

    // Não use block.timestamp nem block.prevrandao para sortear.
    // Para aleatoriedade verificável, use um serviço próprio para isso, por exemplo o Chainlink VRF.
}
