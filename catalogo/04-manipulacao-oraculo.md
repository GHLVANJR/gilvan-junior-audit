# Módulo 4 — Manipulação de oráculo

## 1. Descrição da falha

Um oráculo é a fonte de preço (ou de outro dado do mundo real) que o contrato usa para emprestar, liquidar ou calcular uma taxa. Se o contrato confia em um preço único e fácil de distorcer — por exemplo, o preço instantâneo de uma pool pequena de DEX — um movimento curto nessa pool pode enganar o cálculo. A defesa é usar uma fonte confiável, conferir se o dado não está velho e, quando fizer sentido, usar uma média ao longo do tempo (TWAP).

## 2. Como reconhecer no código

Procure de onde vem o preço. Desconfie de reserva de pool, saldo de token ou uma única chamada de swap como se fossem um oráculo.

Sinais comuns:

- `getReserves()`, `slot0()`, `getAmountsOut`, `getAmountOut` usados para precificar um empréstimo ou uma garantia
- `balanceOf(enderecoDaPool)` ou `address(this).balance` usados como preço
- Uma única leitura de `latestRoundData` sem checar `updatedAt`, `answeredInRound` ou `sequencerUptime`
- Ausência de desvio máximo, heartbeat (intervalo máximo entre atualizações) ou segunda fonte
- Comentários do tipo “preço da pool” em funções de empréstimo, mint de sintético ou liquidação

Comandos úteis de busca:

```bash
rg -n "getReserves|getAmountsOut|getAmountOut|slot0"
rg -n "latestRoundData|latestAnswer"
rg -n "balanceOf\(.*\).*[Pp]rice|consultarPreco|getPrice"
rg -n "observe\(|twap|TWAP|consult"
```

Se o preço vier de `getReserves` ou de um swap instantâneo, o contrato está frágil. Se vier do Chainlink, ainda falta ver se a leitura confere atualidade.

## 3. Trecho vulnerável de referência pública

**Atenção:** o SWC Registry não tem amostra para este padrão. O trecho abaixo é um **exemplo ilustrativo escrito por Gilvan Junior (licença MIT)**, não é código de terceiros. Ele mostra o sinal clássico: usar o preço instantâneo de uma pool como se fosse um oráculo. O caso público de referência (Harvest Finance) está citado logo abaixo.

```solidity
// EXEMPLO ILUSTRATIVO — autoria: Gilvan Junior (MIT). Não é código de terceiros.
function precoDoToken() public view returns (uint256) {
    (uint112 r0, uint112 r1, ) = par.getReserves();
    return (uint256(r1) * 1e18) / uint256(r0); // preço instantâneo da pool
}
```

Fonte: exemplo ilustrativo original de Gilvan Junior (MIT).

Caso público: Harvest Finance (outubro de 2020), documentação oficial do incidente — https://harvest.finance/docs/other/security/incidents/fusdc-fusdt-economic-attack-oct-26-2020 (a página não traz código; descreve que o valor dos ativos numa pool da Curve foi distorcido e usado para obter cotas dos cofres a preço favorável).

## 4. Patch (proteção)

Leia um Data Feed da Chainlink e recuse preço velho, rodada inválida ou valor não positivo. Em alguns casos, uma TWAP de uma pool profunda pode complementar essa checagem; sozinha, em um mercado fino, a TWAP não basta.

```solidity
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract PrecoComChecagem {
    AggregatorV3Interface public immutable feed;
    uint256 public constant MAX_IDADE = 1 hours;

    constructor(address feed_) {
        feed = AggregatorV3Interface(feed_);
    }

    function precoAtual() public view returns (uint256) {
        (uint80 roundId, int256 answer, , uint256 updatedAt, uint80 answeredInRound) =
            feed.latestRoundData();
        require(answer > 0, "preco invalido");
        require(updatedAt > 0 && block.timestamp - updatedAt <= MAX_IDADE, "preco velho");
        require(answeredInRound >= roundId, "rodada incompleta");
        return uint256(answer);
    }
}
```

Ajuste `MAX_IDADE` ao heartbeat do feed usado. Em L2, consulte também o feed de uptime do sequenciador, segundo a documentação da Chainlink.

## 5. Fontes públicas

- Chainlink — Using Data Feeds: https://docs.chain.link/data-feeds/using-data-feeds
- Chainlink — L2 sequencer uptime feeds: https://docs.chain.link/data-feeds/l2-sequencer-feeds
- Harvest Finance — documentação do incidente (2020): https://harvest.finance/docs/other/security/incidents/fusdc-fusdt-economic-attack-oct-26-2020
