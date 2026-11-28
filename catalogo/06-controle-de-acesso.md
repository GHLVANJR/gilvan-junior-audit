# Módulo 6 — Controle de acesso

## 1. Descrição da falha

Controle de acesso é a regra de *quem* pode chamar cada função: mint, pause, sacar caixa, mudar parâmetro ou apontar um upgrade. O erro mais comum é deixar uma função perigosa `public` ou `external` sem modificador, ou conferir a identidade com `tx.origin` em vez de `msg.sender`. Sem papéis bem definidos, qualquer carteira pode virar admin. A defesa é simples: cada ação sensível tem um papel, e o contrato confere `msg.sender`.

## 2. Como reconhecer no código

Procure funções que mudam dinheiro, permissão ou parâmetros e veja se existe um modificador. Trate `tx.origin` como sinal de alerta.

Sinais comuns:

- `tx.origin == owner` ou qualquer comparação com `tx.origin`
- Funções `initialize`, `init`, `setup`, `mint`, `withdraw`, `setOwner`, `kill`, `selfdestruct` sem `onlyOwner` / `onlyRole`
- `public` em função que deveria ser `internal` ou `onlyRole`
- Construtor que não grava o `owner`, ou `initialize` que pode ser chamado de novo
- Um único `owner` concentrando todos os poderes, sem papéis separados

Comandos úteis de busca:

```bash
rg -n "tx\.origin"
rg -n "function (initialize|init|setup|mint|withdraw|setOwner|renounce)"
rg -n "onlyOwner|onlyRole|AccessControl|Ownable"
rg -n "selfdestruct|suicide"
```

Se achar `tx.origin`, marque como problema. Se achar `mint` ou `withdraw` sem modificador, leia a função inteira: ela pode estar aberta.

## 3. Trecho vulnerável de referência pública

Trecho do exemplo público `mycontract.sol` (SWC Registry): a função confere `tx.origin` em vez de `msg.sender`. A versão corrigida do SWC troca só essa comparação.

```solidity
function sendTo(address receiver, uint amount) public {
    require(tx.origin == owner);
    receiver.transfer(amount);
}
```

Fonte: SWC-115, amostra `mycontract.sol` — https://swcregistry.io/docs/SWC-115. Cabeçalho original: @source https://consensys.github.io/smart-contract-best-practices/recommendations/#avoid-using-txorigin, @author Consensys Diligence, modificado por Gerhard Wagner. Licença do SWC Registry: MIT.

## 4. Patch (proteção)

Use `msg.sender` e papéis da OpenZeppelin. Nunca autorize com `tx.origin`:

```solidity
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

contract Tesouro is AccessControl {
    bytes32 public constant SACADOR_ROLE = keccak256("SACADOR_ROLE");

    event Sacado(address indexed para, uint256 valor);

    constructor(address admin, address sacador) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(SACADOR_ROLE, sacador);
    }

    function sacar(address pagavel, uint256 valor) external onlyRole(SACADOR_ROLE) {
        require(pagavel != address(0), "endereco invalido");
        (bool ok, ) = payable(pagavel).call{value: valor}("");
        require(ok, "envio falhou");
        emit Sacado(pagavel, valor);
    }
}
```

`Ownable` serve para um dono só. Se houver vários tipos de poder (mint, pause, upgrade), prefira `AccessControl` e, no futuro, um timelock no papel de admin.

## 5. Fontes públicas

- SWC-105 (Unprotected Ether Withdrawal): https://swcregistry.io/docs/SWC-105
- SWC-115 (Authorization through tx.origin): https://swcregistry.io/docs/SWC-115
- OpenZeppelin — Access Control: https://docs.openzeppelin.com/contracts/5.x/access-control
