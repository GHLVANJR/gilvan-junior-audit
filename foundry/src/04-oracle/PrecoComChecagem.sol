// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

/// @title Leitura de Data Feed da Chainlink com checagens de validade
contract PrecoComChecagem {
    AggregatorV3Interface public immutable feed;
    uint256 public immutable maxIdade; // heartbeat máximo aceito, em segundos
    int256 public immutable precoMinimo; // faixa de sanidade
    int256 public immutable precoMaximo;

    constructor(address feed_, uint256 maxIdade_, int256 precoMinimo_, int256 precoMaximo_) {
        require(feed_ != address(0), "feed invalido");
        require(maxIdade_ > 0, "idade invalida");
        require(precoMinimo_ > 0 && precoMaximo_ > precoMinimo_, "faixa invalida");
        feed = AggregatorV3Interface(feed_);
        maxIdade = maxIdade_;
        precoMinimo = precoMinimo_;
        precoMaximo = precoMaximo_;
    }

    function precoAtual() public view returns (uint256) {
        (uint80 roundId, int256 answer, , uint256 updatedAt, uint80 answeredInRound) = feed.latestRoundData();
        require(answer > 0, "preco invalido");
        require(updatedAt > 0 && block.timestamp - updatedAt <= maxIdade, "preco velho");
        require(answeredInRound >= roundId, "rodada incompleta");
        require(answer >= precoMinimo && answer <= precoMaximo, "preco fora da faixa");
        return uint256(answer);
    }

    // Em mercados finos, uma TWAP (média no tempo) de uma pool profunda pode complementar
    // este feed; sozinha, a TWAP não substitui as checagens acima.
}
