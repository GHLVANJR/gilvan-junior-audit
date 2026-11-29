// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {stdError} from "forge-std/StdError.sol";
import {SafeCast} from "@openzeppelin/contracts/utils/math/SafeCast.sol";
import {ContaSegura} from "../src/07-overflow/ContaSegura.sol";

contract OverflowTest is Test {
    ContaSegura internal conta;
    address internal usuario = address(0xA11CE);

    function setUp() public {
        conta = new ContaSegura();
        vm.deal(usuario, 10 ether);
    }

    function test_caminhoLegitimo_depositoSaqueELacoLimitado() public {
        vm.prank(usuario);
        conta.depositar{value: 1 ether}();
        assertEq(conta.saldos(usuario), 1 ether);

        vm.prank(usuario);
        conta.sacar(0.4 ether);
        assertEq(conta.saldos(usuario), 0.6 ether);
        assertEq(usuario.balance, 9.4 ether);

        assertEq(conta.somaNoLaco(100), 100);
        assertEq(conta.somar(2, 3), 5);
        assertEq(conta.paraUint128(type(uint128).max), type(uint128).max);
    }

    function test_bloqueiaUnderflowOverflowDowncastELacoAcimaDoLimite() public {
        vm.prank(usuario);
        conta.depositar{value: 1 ether}();

        vm.prank(usuario);
        vm.expectRevert(bytes("saldo insuficiente"));
        conta.sacar(1 ether + 1);

        vm.expectRevert(stdError.arithmeticError);
        conta.somar(type(uint256).max, 1);

        vm.expectRevert(
            abi.encodeWithSelector(SafeCast.SafeCastOverflowedUintDowncast.selector, 128, uint256(type(uint128).max) + 1)
        );
        conta.paraUint128(uint256(type(uint128).max) + 1);

        vm.expectRevert(bytes("limite"));
        conta.somaNoLaco(101);
    }
}
