// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

/// @title Lógica atrás de um proxy UUPS, com upgrade só pelo timelock
contract LogicaSegura is AccessControlUpgradeable, UUPSUpgradeable {
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    // Slot EIP-1967 da implementação: keccak256("eip1967.proxy.implementation") - 1.
    // O proxy guarda o endereço da lógica neste slot, não em uma variável comum.
    bytes32 public constant SLOT_IMPLEMENTACAO_EIP1967 =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers(); // trava a implementação: initialize só roda no proxy
    }

    function initialize(address timelock) public initializer {
        require(timelock != address(0), "timelock invalido");
        __AccessControl_init();
        // No OpenZeppelin v5.7 o UUPS é sem estado e não tem __UUPSUpgradeable_init.
        _grantRole(DEFAULT_ADMIN_ROLE, timelock);
        _grantRole(UPGRADER_ROLE, timelock); // o papel fica no TimelockController, não numa carteira solta
    }

    function versao() public pure virtual returns (uint256) {
        return 1;
    }

    function _authorizeUpgrade(address novo) internal override onlyRole(UPGRADER_ROLE) {
        require(novo != address(0), "implementacao invalida");
    }
}
