// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

/// @notice Exemplo mínimo do padrão frágil: a troca de lógica não tem papel nem espera.
/// Este contrato só ilustra o padrão. Não é um passo a passo de ataque.
contract LogicaSemTrava {
    address public implementacao;
    address public admin;

    constructor() {
        admin = msg.sender;
        implementacao = address(this);
    }

    // Qualquer chamador consegue apontar uma lógica nova, na hora.
    function upgradeTo(address novaLogica) external {
        implementacao = novaLogica;
    }
}
