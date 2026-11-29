// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {PrazoComFolga} from "../src/05-timestamp/PrazoComFolga.sol";

contract TimestampTest is Test {
    PrazoComFolga internal prazo;
    address internal dono = address(0xA11CE);
    uint256 internal constant DURACAO = 1 days;

    function setUp() public {
        vm.warp(1_700_000_000);
        prazo = new PrazoComFolga(DURACAO, dono);
    }

    function test_caminhoLegitimo_reivindicaDepoisDoPrazo() public {
        assertTrue(prazo.prazoAindaVale());
        assertFalse(prazo.depoisDoPrazo());

        vm.warp(prazo.fimDoPrazo() + 1);
        assertTrue(prazo.depoisDoPrazo());
        assertFalse(prazo.prazoAindaVale());

        vm.prank(dono);
        prazo.reivindicar();
        assertTrue(prazo.reivindicado());
    }

    function test_bloqueiaReivindicacaoAntesDoPrazoEDeEstranho() public {
        vm.expectRevert(bytes("ainda no prazo"));
        vm.prank(dono);
        prazo.reivindicar();

        // FOLGA é 2 minutos: ainda há folga 3 minutos antes do fim.
        vm.warp(prazo.fimDoPrazo() - 3 minutes);
        assertTrue(prazo.prazoAindaVale());
        vm.expectRevert(bytes("ainda no prazo"));
        vm.prank(dono);
        prazo.reivindicar();

        vm.warp(prazo.fimDoPrazo() + 1);
        vm.expectRevert(bytes("nao autorizado"));
        vm.prank(address(0xBEEF));
        prazo.reivindicar();
    }
}
