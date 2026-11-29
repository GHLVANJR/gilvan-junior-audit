// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Ownable2Step} from "@openzeppelin/contracts/access/Ownable2Step.sol";

/// @title Tesouro com papéis, initialize protegido e saque só por msg.sender
contract Tesouro is Initializable, AccessControl {
    bytes32 public constant SACADOR_ROLE = keccak256("SACADOR_ROLE");

    event Sacado(address indexed para, uint256 valor);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers(); // se esta for a implementação atrás de um proxy, trava o initialize aqui
    }

    function initialize(address admin, address sacador) external initializer {
        require(admin != address(0) && sacador != address(0), "endereco invalido");
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(SACADOR_ROLE, sacador);
    }

    function sacar(address pagavel, uint256 valor) external onlyRole(SACADOR_ROLE) {
        require(pagavel != address(0), "endereco invalido");
        (bool ok, ) = payable(pagavel).call{value: valor}("");
        require(ok, "envio falhou");
        emit Sacado(pagavel, valor);
    }

    receive() external payable {}
}

/// @title Alternativa com um dono só: transferência de ownership em dois passos
contract AdminDoisPassos is Ownable2Step {
    constructor(address donoInicial) Ownable(donoInicial) {}
}
