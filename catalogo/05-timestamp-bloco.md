# Módulo 5 — Dependência de timestamp e número do bloco

## 1. Descrição da falha

`block.timestamp` (o relógio do bloco) e `block.number` são valores que o validador ou o minerador conseguem ajustar dentro de uma faixa curta. Por isso, eles servem bem para prazos longos (dias, semanas), mas são uma base fraca para sorteio, desempate em segundos ou qualquer lógica em que um atraso de uns poucos segundos muda o resultado. Em resumo: use o relógio do bloco com folga, nunca como fonte de aleatoriedade.

## 2. Como reconhecer no código

Procure uso de tempo ou número de bloco para decidir ganhador, juros de poucos segundos, ou abertura de um leilão no segundo exato.

Sinais comuns:

- `block.timestamp`, `block.number` ou o alias antigo `now`
- Comparações do tipo `== deadline` (igualdade exata) em vez de `>=` ou `<=` com folga
- Sorteio com `keccak256(abi.encodePacked(block.timestamp, block.difficulty, block.prevrandao))`
- Juros, vesting ou expiração que mudam de forma relevante com variação de 15 a 30 segundos
- `blockhash(block.number)` (sempre zero no bloco atual) ou `blockhash` de um bloco já antigo demais

Comandos úteis de busca:

```bash
rg -n "block\.timestamp|block\.number|\bnow\b"
rg -n "block\.difficulty|block\.prevrandao|blockhash"
rg -n "random|sorteio|lottery|deadline"
```

Se o contrato usa o timestamp só para um prazo de dias, o risco costuma ser baixo. Se usa para sortear ou para um limite de poucos segundos, o desenho precisa mudar.

## 3. Trecho vulnerável de referência pública

Trecho do construtor do exemplo público `guess_the_random_number.sol` (desafio Capture the Ether, SWC Registry): a “resposta secreta” é calculada só com valores do bloco (`blockhash` e `now`), que não são segredo nem aleatórios de verdade.

```solidity
function GuessTheRandomNumberChallenge() public payable {
    require(msg.value == 1 ether);
    answer = uint8(keccak256(block.blockhash(block.number - 1), now));
}
```

Fonte: SWC-120, amostra `guess_the_random_number.sol` — https://swcregistry.io/docs/SWC-120. Cabeçalho original: @source https://capturetheether.com/challenges/lotteries/guess-the-random-number/, @author Steve Marx. Licença do SWC Registry: MIT.

## 4. Patch (proteção)

Aceite uma folga no prazo e nunca use o relógio do bloco para sortear. Para aleatoriedade verificável, use um serviço próprio para isso (por exemplo, Chainlink VRF). Para prazos, compare com tolerância:

```solidity
contract PrazoComFolga {
    uint256 public constant FOLGA = 2 minutes;
    uint256 public fimDoPrazo;

    constructor(uint256 duracao) {
        fimDoPrazo = block.timestamp + duracao;
    }

    function prazoAindaVale() public view returns (bool) {
        // aceita pequena variação do relógio do bloco
        return block.timestamp + FOLGA < fimDoPrazo;
    }

    function depoisDoPrazo() public view returns (bool) {
        return block.timestamp > fimDoPrazo;
    }
}
```

Não escreva `require(block.timestamp == fimDoPrazo)`. Prefira intervalos (`>`, `<`) e, para sorteio, uma fonte externa verificável, não `block.timestamp` nem `block.prevrandao` sozinhos.

## 5. Fontes públicas

- SWC-116 (Block values as a proxy for time): https://swcregistry.io/docs/SWC-116
- SWC-120 (Weak Sources of Randomness from Chain Attributes): https://swcregistry.io/docs/SWC-120
