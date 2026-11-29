// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";
import {TokenComPapel} from "../src/03-backdoor/TokenComPapel.sol";

contract BackdoorTest is Test {
    TokenComPapel internal token;
    address internal admin = address(0xA11CE);
    address internal minter = address(0x111);
    address internal freezer = address(0x222);
    address internal estranho = address(0xBEEF);
    address internal titular = address(0xCAFE);
    uint256 internal constant TETO = 1_000 ether;

    function setUp() public {
        token = new TokenComPapel(TETO, admin, minter, freezer);
    }

    function test_caminhoLegitimo_mintEFreezeComPapel() public {
        vm.prank(minter);
        token.mint(titular, 10 ether);
        assertEq(token.balanceOf(titular), 10 ether);
        assertEq(token.totalSupply(), 10 ether);

        vm.expectEmit(true, false, false, true);
        emit TokenComPapel.ContaCongelada(titular);
        vm.prank(freezer);
        token.congelar(titular);
        assertTrue(token.congelada(titular));

        vm.prank(titular);
        vm.expectRevert(bytes("remetente congelado"));
        token.transfer(estranho, 1 ether);

        vm.prank(freezer);
        token.descongelar(titular);
        vm.prank(titular);
        token.transfer(estranho, 1 ether);
        assertEq(token.balanceOf(estranho), 1 ether);
    }

    function test_bloqueiaMintAcimaDoTetoEChamadorSemPapel() public {
        vm.expectRevert(
            abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, estranho, token.MINTER_ROLE())
        );
        vm.prank(estranho);
        token.mint(titular, 1 ether);

        vm.expectRevert(bytes("acima do teto"));
        vm.prank(minter);
        token.mint(titular, TETO + 1);

        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector, estranho, token.FREEZER_ROLE()
            )
        );
        vm.prank(estranho);
        token.congelar(titular);
    }
}
