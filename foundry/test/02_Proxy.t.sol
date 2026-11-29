// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import {TimelockController} from "@openzeppelin/contracts/governance/TimelockController.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {LogicaSegura} from "../src/02-proxy/LogicaSegura.sol";
import {LogicaSeguraV2} from "../src/02-proxy/LogicaSeguraV2.sol";

contract ProxyTest is Test {
    uint256 internal constant ATRASO = 1 days;

    LogicaSegura internal logica;
    TimelockController internal timelock;
    address internal propositor = address(0xA11CE);
    address internal executor = address(0xE1);
    address internal estranho = address(0xBEEF);

    function setUp() public {
        address[] memory propositores = new address[](1);
        propositores[0] = propositor;
        address[] memory executores = new address[](1);
        executores[0] = executor;
        timelock = new TimelockController(ATRASO, propositores, executores, address(0));

        LogicaSegura implementacao = new LogicaSegura();
        ERC1967Proxy proxy = new ERC1967Proxy(
            address(implementacao), abi.encodeCall(LogicaSegura.initialize, (address(timelock)))
        );
        logica = LogicaSegura(address(proxy));
    }

    function test_caminhoLegitimo_upgradePeloTimelock() public {
        assertEq(logica.versao(), 1);

        LogicaSeguraV2 v2 = new LogicaSeguraV2();
        bytes memory dados = abi.encodeCall(UUPSUpgradeable.upgradeToAndCall, (address(v2), bytes("")));

        vm.prank(propositor);
        timelock.schedule(address(logica), 0, dados, bytes32(0), bytes32(0), ATRASO);

        // Antes do atraso, o execute ainda não pode rodar.
        vm.prank(executor);
        vm.expectRevert();
        timelock.execute(address(logica), 0, dados, bytes32(0), bytes32(0));

        vm.warp(block.timestamp + ATRASO);
        vm.prank(executor);
        timelock.execute(address(logica), 0, dados, bytes32(0), bytes32(0));

        assertEq(logica.versao(), 2);

        bytes32 slot = logica.SLOT_IMPLEMENTACAO_EIP1967();
        address implementada = address(uint160(uint256(vm.load(address(logica), slot))));
        assertEq(implementada, address(v2));
    }

    function test_bloqueiaUpgradeSemPapelEInitializeDuplo() public {
        LogicaSeguraV2 v2 = new LogicaSeguraV2();

        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector, estranho, logica.UPGRADER_ROLE()
            )
        );
        vm.prank(estranho);
        UUPSUpgradeable(address(logica)).upgradeToAndCall(address(v2), bytes(""));

        // Uma carteira qualquer também não pode pular o timelock chamando o upgrade direto.
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector, address(this), logica.UPGRADER_ROLE()
            )
        );
        UUPSUpgradeable(address(logica)).upgradeToAndCall(address(v2), bytes(""));

        vm.expectRevert(Initializable.InvalidInitialization.selector);
        logica.initialize(address(timelock));
    }
}
