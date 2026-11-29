// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {Tesouro, AdminDoisPassos} from "../src/06-access-control/Tesouro.sol";

contract AccessControlTest is Test {
    Tesouro internal tesouro;
    Tesouro internal implementacao;
    AdminDoisPassos internal adminDoisPassos;
    address internal admin = address(0xA11CE);
    address internal sacador = address(0x5ACA);
    address internal estranho = address(0xBEEF);
    address internal novoDono = address(0xD0);

    function setUp() public {
        implementacao = new Tesouro();
        ERC1967Proxy proxy = new ERC1967Proxy(
            address(implementacao), abi.encodeCall(Tesouro.initialize, (admin, sacador))
        );
        tesouro = Tesouro(payable(address(proxy)));
        vm.deal(address(tesouro), 1 ether);
        adminDoisPassos = new AdminDoisPassos(admin);
    }

    function test_caminhoLegitimo_saqueEOwnershipEmDoisPassos() public {
        uint256 antes = sacador.balance;
        vm.prank(sacador);
        tesouro.sacar(sacador, 0.25 ether);
        assertEq(sacador.balance, antes + 0.25 ether);

        assertEq(adminDoisPassos.owner(), admin);
        vm.prank(admin);
        adminDoisPassos.transferOwnership(novoDono);
        // O dono só muda depois do acceptOwnership.
        assertEq(adminDoisPassos.owner(), admin);
        vm.prank(novoDono);
        adminDoisPassos.acceptOwnership();
        assertEq(adminDoisPassos.owner(), novoDono);
    }

    function test_bloqueiaSaqueSemPapelEInitializeRepetido() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector, estranho, tesouro.SACADOR_ROLE()
            )
        );
        vm.prank(estranho);
        tesouro.sacar(estranho, 0.1 ether);

        vm.expectRevert(Initializable.InvalidInitialization.selector);
        tesouro.initialize(admin, sacador);

        vm.expectRevert(Initializable.InvalidInitialization.selector);
        implementacao.initialize(admin, sacador);

        vm.expectRevert();
        vm.prank(estranho);
        adminDoisPassos.transferOwnership(estranho);
    }
}
