# Módulo 1 — Reentrância

## 1. Descrição da falha

Reentrância acontece quando um contrato envia ether ou tokens e, antes de atualizar o próprio estado, o destinatário consegue chamar a mesma função de novo. Na segunda chamada, o contrato ainda “acha” que o saldo antigo está lá e pode pagar duas vezes. Esse é um dos erros mais conhecidos em contratos inteligentes. A regra de ouro é: primeiro atualize os saldos e os marcadores (flags), depois interaja com outros contratos.

## 2. Como reconhecer no código

Procure envio de ether ou chamada externa que acontece *antes* de zerar ou diminuir o saldo. Também procure a falta de um protetor como `nonReentrant`.

Sinais comuns:

- `.call{value: ...}("")` antes de alterar `balances[msg.sender]`
- `.transfer(` ou `.send(` em funções de saque
- Chamada a outro token (`transfer`, `transferFrom`, `safeTransfer`) no meio de uma função que ainda vai mudar um mapeamento
- Funções `withdraw`, `claim`, `harvest` ou `redeem` sem o modificador `nonReentrant`
- Uso de `call` genérico com valor, que entrega o controle para o destinatário

Comandos úteis de busca (rode na pasta do contrato):

```bash
rg -n "\.call\{value"
rg -n "\.transfer\(|\.send\("
rg -n "withdraw|claim|harvest|redeem"
rg -n "nonReentrant|ReentrancyGuard"
```

Se achar `.call{value` ou um saque sem `nonReentrant`, leia a função completa e confira a ordem: o estado precisa mudar *antes* da chamada externa.

## 3. Trecho vulnerável de referência pública

Trecho da função `withdraw` do exemplo público `simple_dao.sol` (SWC Registry). Repare que o envio de ether acontece **antes** de o saldo ser diminuído. A versão corrigida do próprio SWC (`simple_dao_fixed.sol`) apenas inverte a ordem dessas duas linhas.

```solidity
function withdraw(uint amount) public{
  if (credit[msg.sender]>= amount) {
    require(msg.sender.call.value(amount)());
    credit[msg.sender]-=amount;
  }
}
```

Fonte: SWC-107, amostra `simple_dao.sol` — https://swcregistry.io/docs/SWC-107. Cabeçalho original do arquivo: @source http://blockchain.unica.it/projects/ethereum-survey/attacks.html#simpledao, @author Atzei N., Bartoletti M., Cimoli T., modificado por Josselin Feist. Licença do SWC Registry: MIT (aviso na página de licença deste material).

Caso público histórico: The DAO (2016) — comunicado da Ethereum Foundation: https://blog.ethereum.org/2016/06/17/critical-update-re-dao-vulnerability

## 4. Patch (proteção)

Use o padrão *checks-effects-interactions* (primeiro confere, depois altera o estado, por último fala com outro contrato) e o `ReentrancyGuard` da OpenZeppelin:

```solidity
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract CofreSeguro is ReentrancyGuard {
    mapping(address => uint256) public saldos;

    function sacar(uint256 valor) external nonReentrant {
        require(saldos[msg.sender] >= valor, "saldo insuficiente");
        saldos[msg.sender] -= valor; // atualiza ANTES da chamada
        (bool ok, ) = payable(msg.sender).call{value: valor}("");
        require(ok, "envio falhou");
    }
}
```

Não use só `.transfer` ou `.send` como defesa: o limite antigo de gás deles já quebrou integrações e não substitui a ordem correta nem o `nonReentrant`.

## 5. Fontes públicas

- SWC-107 (Reentrancy): https://swcregistry.io/docs/SWC-107
- OpenZeppelin — ReentrancyGuard: https://docs.openzeppelin.com/contracts/5.x/api/utils#ReentrancyGuard
- Ethereum Foundation — comunicado sobre a DAO (2016): https://blog.ethereum.org/2016/06/17/critical-update-re-dao-vulnerability
