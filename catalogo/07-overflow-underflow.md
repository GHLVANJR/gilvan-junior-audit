# Módulo 7 — Overflow e underflow de inteiros

## 1. Descrição da falha

Overflow é quando uma soma passa do valor máximo do tipo (por exemplo, `uint256`) e “volta” para um número pequeno. Underflow é o contrário: uma subtração passa de zero e vira um número enorme. Antes do Solidity 0.8, isso acontecia em silêncio. A partir do Solidity 0.8, a conta padrão reverte se estourar. O risco de hoje está sobretudo nos blocos `unchecked` e em código antigo compilado com `pragma` menor que `0.8.0`.

## 2. Como reconhecer no código

Olhe a versão do compilador e, em código 0.8 ou mais novo, procure `unchecked`. Em código antigo, toda soma e subtração de saldo merece atenção, principalmente se não usa `SafeMath`.

Sinais comuns:

- `pragma solidity ^0.7` ou qualquer versão menor que `0.8.0`
- Blocos `unchecked { ... }` com `+`, `-`, `*` ou `++` / `--` em saldos
- Assembly (`assembly`) fazendo `add`, `sub` ou `mul` sem checagem
- Comentário “economia de gás” ao lado de uma conta que altera saldo ou oferta
- Biblioteca `SafeMath` (sinal de código antigo; no 0.8 ela não é mais necessária no caminho padrão)

Comandos úteis de busca:

```bash
rg -n "pragma solidity"
rg -n "unchecked"
rg -n "SafeMath"
rg -n "assembly"
```

Se achar `unchecked`, leia o bloco inteiro e pergunte: essa conta pode estourar com um valor escolhido pelo usuário? Se a versão for menor que 0.8, o risco vale para quase toda aritmética de saldo.

## 3. Trecho vulnerável de referência pública

Trecho do exemplo público `integer_overflow_minimal.sol` (SWC Registry), escrito para Solidity antigo (0.4): a subtração `count -= input` não é checada, então um valor maior que `count` “dá a volta”. No Solidity 0.8 ou superior essa conta reverte por padrão.

```solidity
pragma solidity ^0.4.19;

contract IntegerOverflowMinimal {
    uint public count = 1;

    function run(uint256 input) public {
        count -= input;
    }
}
```

Fonte: SWC-101, amostra `integer_overflow_minimal.sol` — https://swcregistry.io/docs/SWC-101. Licença do SWC Registry: MIT.

## 4. Patch (proteção)

Compile com Solidity 0.8 ou superior e deixe a checagem padrão ligada. Use `unchecked` só quando a conta for claramente segura (por exemplo, um acumulador limitado por um laço já limitado):

```solidity
pragma solidity ^0.8.20;

contract ContaSegura {
    mapping(address => uint256) public saldos;

    function depositar() external payable {
        saldos[msg.sender] += msg.value; // reverte se estourar (raro em uint256)
    }

    function sacar(uint256 valor) external {
        require(saldos[msg.sender] >= valor, "saldo insuficiente");
        saldos[msg.sender] -= valor; // reverte em underflow
        (bool ok, ) = payable(msg.sender).call{value: valor}("");
        require(ok, "envio falhou");
    }

    function somaNoLaco(uint256 vezes) external pure returns (uint256 total) {
        require(vezes <= 100, "limite");
        // aqui o teto do laço torna o overflow impossível
        unchecked {
            for (uint256 i = 0; i < vezes; ++i) {
                total += 1;
            }
        }
    }
}
```

Não desligue a checagem em contas com valor vindo do usuário. Se precisar manter um contrato antigo (< 0.8), use `SafeMath` ou, melhor, planeje a migração para 0.8+.

## 5. Fontes públicas

- SWC-101 (Integer Overflow and Underflow): https://swcregistry.io/docs/SWC-101
- Documentação do Solidity — aritmética checada e `unchecked`: https://docs.soliditylang.org/en/latest/control-structures.html#checked-or-unchecked-arithmetic
