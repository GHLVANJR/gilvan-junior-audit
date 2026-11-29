// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PrecoComChecagem} from "../src/04-oracle/PrecoComChecagem.sol";

/// @dev Dublê de feed só para o teste unitário, não é um contrato de ataque.
contract FeedMock is AggregatorV3Interface {
    uint80 public rId;
    int256 public ans;
    uint256 public upd;
    uint80 public ansRound;

    function set(uint80 roundId_, int256 answer_, uint256 updatedAt_, uint80 answeredInRound_) external {
        rId = roundId_;
        ans = answer_;
        upd = updatedAt_;
        ansRound = answeredInRound_;
    }

    function decimals() external pure returns (uint8) {
        return 8;
    }

    function description() external pure returns (string memory) {
        return "mock";
    }

    function version() external pure returns (uint256) {
        return 1;
    }

    function getRoundData(uint80)
        external
        view
        returns (uint80, int256, uint256, uint256, uint80)
    {
        return (rId, ans, 0, upd, ansRound);
    }

    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80) {
        return (rId, ans, 0, upd, ansRound);
    }
}

contract OracleTest is Test {
    FeedMock internal feed;
    PrecoComChecagem internal preco;
    uint256 internal constant MAX_IDADE = 1 hours;
    int256 internal constant MINIMO = 1_000;
    int256 internal constant MAXIMO = 10_000_000_000; // 100 com 8 casas, folga ampla

    function setUp() public {
        feed = new FeedMock();
        preco = new PrecoComChecagem(address(feed), MAX_IDADE, MINIMO, MAXIMO);
        // bloco inicial com folga para testar preço velho
        vm.warp(100_000);
    }

    function _feedValido() internal {
        feed.set(10, 50_000_000, block.timestamp, 10); // 0,5 com 8 casas, dentro da faixa
    }

    function test_caminhoLegitimo_precoValido() public {
        _feedValido();
        assertEq(preco.precoAtual(), 50_000_000);
    }

    function test_bloqueiaPrecoInvalidoVelhoIncompletoOuForaDaFaixa() public {
        // answer <= 0
        feed.set(10, 0, block.timestamp, 10);
        vm.expectRevert(bytes("preco invalido"));
        preco.precoAtual();

        feed.set(10, -1, block.timestamp, 10);
        vm.expectRevert(bytes("preco invalido"));
        preco.precoAtual();

        // updatedAt velho
        feed.set(10, 50_000_000, block.timestamp - MAX_IDADE - 1, 10);
        vm.expectRevert(bytes("preco velho"));
        preco.precoAtual();

        // rodada incompleta
        feed.set(10, 50_000_000, block.timestamp, 9);
        vm.expectRevert(bytes("rodada incompleta"));
        preco.precoAtual();

        // fora da faixa de sanidade
        feed.set(10, MINIMO - 1, block.timestamp, 10);
        vm.expectRevert(bytes("preco fora da faixa"));
        preco.precoAtual();
    }
}
