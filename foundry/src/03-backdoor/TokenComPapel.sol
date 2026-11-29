// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title Token com mint limitado, papéis separados e freeze só pelo timelock/multisig
contract TokenComPapel is ERC20, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant FREEZER_ROLE = keccak256("FREEZER_ROLE");

    uint256 public immutable TETO;
    mapping(address => bool) public congelada;

    event Mintado(address indexed para, uint256 valor);
    event ContaCongelada(address indexed conta);
    event ContaDescongelada(address indexed conta);

    constructor(uint256 teto, address admin, address minter, address freezer) ERC20("Exemplo", "EXM") {
        require(teto > 0, "teto invalido");
        require(admin != address(0) && minter != address(0) && freezer != address(0), "endereco invalido");
        TETO = teto;
        // admin, minter e freezer devem ser um timelock ou uma multisig, não uma carteira solta
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, minter);
        _grantRole(FREEZER_ROLE, freezer);
    }

    function mint(address para, uint256 valor) external onlyRole(MINTER_ROLE) {
        require(para != address(0), "endereco invalido");
        require(totalSupply() + valor <= TETO, "acima do teto");
        _mint(para, valor);
        emit Mintado(para, valor);
    }

    function congelar(address conta) external onlyRole(FREEZER_ROLE) {
        require(conta != address(0), "endereco invalido");
        require(!congelada[conta], "ja congelada");
        congelada[conta] = true;
        emit ContaCongelada(conta);
    }

    function descongelar(address conta) external onlyRole(FREEZER_ROLE) {
        require(congelada[conta], "nao congelada");
        congelada[conta] = false;
        emit ContaDescongelada(conta);
    }

    function _update(address from, address to, uint256 value) internal override {
        require(from == address(0) || !congelada[from], "remetente congelado");
        require(to == address(0) || !congelada[to], "destinatario congelado");
        super._update(from, to, value);
    }

    // Não existe adminCall: o contrato não executa alvo.call(dados) com parâmetros livres.
}
