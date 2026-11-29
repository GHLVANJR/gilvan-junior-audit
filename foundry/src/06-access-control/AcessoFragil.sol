// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

/// @notice Exemplo mínimo do padrão frágil: autorização com tx.origin e initialize aberto.
/// Este contrato só ilustra o padrão. Não é um passo a passo de ataque.
contract AcessoFragil {
    address public owner;

    // Padrão frágil: initialize pode ser chamado de novo por qualquer pessoa.
    function initialize(address dono) external {
        owner = dono;
    }

    // Padrão frágil: tx.origin não identifica quem de fato chamou o contrato.
    function sacar(address pagavel, uint256 valor) public {
        require(tx.origin == owner);
        (bool ok, ) = payable(pagavel).call{value: valor}("");
        require(ok, "envio falhou");
    }

    receive() external payable {}
}
