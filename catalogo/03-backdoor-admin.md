# Módulo 3 — Backdoor de admin (mint secreto, freeze e adminCall)

## 1. Descrição da falha

Backdoor, neste catálogo, é uma função privilegiada escondida ou mal documentada, que um admin pode usar para criar tokens do nada, congelar contas ou executar uma chamada arbitrária no contrato. Isso não é sempre um “bug de código”: muitas vezes a função está lá de propósito, mas quem usa o token não foi avisado. Em uma auditoria, o ponto é achar esses poderes e deixar claro quem controla o quê.

## 2. Como reconhecer no código

Procure funções que só o dono pode chamar e que alteram oferta, bloqueiam transferências ou executam dados crus. Preste atenção em nomes genéricos (`execute`, `adminCall`, `multicall`, `functionCall`).

Sinais comuns:

- `mint` ou `mintTo` protegido só por `onlyOwner` / `onlyRole`, sem teto de emissão
- `freeze`, `blacklist`, `pause`, `blockAccount` que impedem uma carteira de mover tokens
- `adminCall`, `execute`, `exec`, `functionCall` com `address` + `bytes` livres
- Função que altera `owner`, `minter` ou `controller` sem evento claro
- Código ofuscado: funções com nome curto, comentário vazio ou visibilidade `internal` chamada por um proxy admin

Comandos úteis de busca:

```bash
rg -n "function mint|onlyOwner.*mint|mint\("
rg -n "freeze|blacklist|blockAccount|isBlacklisted"
rg -n "adminCall|function execute\(|\.call\("
rg -n "onlyOwner|onlyAdmin|onlyRole"
```

Se achar `mint`, `freeze`/`blacklist` ou um `execute`/`adminCall` genérico, anote o papel, se a ação emite evento e se existe um teto ou um timelock.

## 3. Trecho vulnerável de referência pública

Exemplo público extremo `simple_suicide.sol` (SWC Registry): uma função destrutiva **sem nenhuma restrição de quem pode chamar**. Na vida real, a versão “backdoor” costuma ser a mesma ideia, mas escondida atrás de um único dono, sem aviso a quem usa o contrato.

```solidity
pragma solidity ^0.4.22;

contract SimpleSuicide {

  function sudicideAnyone() {
    selfdestruct(msg.sender);
  }

}
```

Fonte: SWC-106, amostra `simple_suicide.sol` — https://swcregistry.io/docs/SWC-106. Licença do SWC Registry: MIT.

Caso público relacionado: biblioteca da Parity Wallet destruída em novembro de 2017 — https://medium.com/paritytech/a-postmortem-on-the-parity-multi-sig-library-self-destruct-63daca3a4cf7

## 4. Patch (proteção)

Evite um “execute genérico”. Separe papéis, limite o que o admin pode fazer e registre tudo em eventos. Um mint, se existir, deve ter teto e papel próprio:

```solidity
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract TokenComPapel is ERC20, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    uint256 public immutable TETO;

    event Mintado(address indexed para, uint256 valor);

    constructor(uint256 teto, address admin) ERC20("Exemplo", "EXM") {
        TETO = teto;
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, admin);
    }

    function mint(address para, uint256 valor) external onlyRole(MINTER_ROLE) {
        require(totalSupply() + valor <= TETO, "acima do teto");
        _mint(para, valor);
        emit Mintado(para, valor);
    }
}
```

Se o projeto precisa de pausa de emergência, use `Pausable` documentado, não uma lista negra escondida. Não inclua `adminCall` que executa `alvo.call(dados)` com alvo e dados livres.

## 5. Fontes públicas

- SWC-105 (Unprotected Ether Withdrawal): https://swcregistry.io/docs/SWC-105
- SWC-106 (Unprotected SELFDESTRUCT Instruction): https://swcregistry.io/docs/SWC-106
- OpenZeppelin — Access Control: https://docs.openzeppelin.com/contracts/5.x/access-control
