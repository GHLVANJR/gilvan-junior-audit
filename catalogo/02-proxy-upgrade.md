# Módulo 2 — Proxy e upgrade

## 1. Descrição da falha

Muitos contratos usam um *proxy*: o endereço que as pessoas usam fica fixo, e a lógica de verdade fica em outro contrato, chamado via `delegatecall`. Isso permite trocar a lógica depois (um *upgrade*). O risco aparece quando qualquer pessoa, ou um único admin sem espera, pode apontar o proxy para um código novo. Um upgrade mal controlado pode mudar regras, taxas ou permissões de uma hora para outra.

## 2. Como reconhecer no código

Procure padrões de proxy e funções que trocam a implementação. Confira *quem* pode chamar o upgrade e se existe um atraso (timelock) antes da troca.

Sinais comuns:

- `delegatecall`, `upgradeTo`, `upgradeToAndCall`, `proxiableUUID`
- `_authorizeUpgrade`, `UUPSUpgradeable`, `TransparentUpgradeableProxy`
- Leitura ou escrita no slot padrão de implementação da EIP-1967
- Admin único chamando upgrade sem papel separado e sem atraso
- Construtor que deveria ser `initializer` / `disableInitializers` em contrato atualizável

Comandos úteis de busca:

```bash
rg -n "delegatecall"
rg -n "upgradeTo(AndCall)?|_authorizeUpgrade"
rg -n "UUPSUpgradeable|TransparentUpgradeableProxy|BeaconProxy"
rg -n "initializer|disableInitializers"
```

Se achar `upgradeTo` ou `_authorizeUpgrade`, leia quem tem permissão e se a troca passa por um `TimelockController`.

## 3. Trecho vulnerável de referência pública

Trecho do exemplo público `proxy.sol` (SWC Registry): a função `forward` repassa por `delegatecall` os dados escolhidos por **qualquer pessoa**, para um endereço também escolhido por qualquer pessoa.

```solidity
contract Proxy {

  address owner;

  constructor() public {
    owner = msg.sender;
  }

  function forward(address callee, bytes _data) public {
    require(callee.delegatecall(_data));
  }

}
```

Fonte: SWC-112, amostra `proxy.sol` — https://swcregistry.io/docs/SWC-112. Licença do SWC Registry: MIT.

Casos públicos: Parity Wallet, julho de 2017 (`delegatecall` + `initWallet` sem trava) — https://www.openzeppelin.com/news/on-the-parity-wallet-multisig-hack-405a8c12e8f7 ; Parity, novembro de 2017 (biblioteca destruída) — https://medium.com/paritytech/a-postmortem-on-the-parity-multi-sig-library-self-destruct-63daca3a4cf7

## 4. Patch (proteção)

No padrão UUPS, só um papel específico deve autorizar o upgrade. Na prática, esse papel deve ser um timelock, não uma carteira solta:

```solidity
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";

contract LogicaSegura is UUPSUpgradeable, AccessControlUpgradeable {
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    function initialize(address timelock) public initializer {
        __UUPSUpgradeable_init();
        __AccessControl_init();
        _grantRole(DEFAULT_ADMIN_ROLE, timelock);
        _grantRole(UPGRADER_ROLE, timelock); // o timelock, não um EOA
    }

    function _authorizeUpgrade(address) internal override onlyRole(UPGRADER_ROLE) {}
}
```

O `TimelockController` da OpenZeppelin faz a comunidade (ou um time) ver a proposta e esperar um prazo antes da troca.

## 5. Fontes públicas

- SWC-112 (Delegatecall to Untrusted Callee): https://swcregistry.io/docs/SWC-112
- OpenZeppelin — UUPSUpgradeable: https://docs.openzeppelin.com/contracts/5.x/api/proxy#UUPSUpgradeable
- OpenZeppelin — TimelockController: https://docs.openzeppelin.com/contracts/5.x/api/governance#TimelockController
- OpenZeppelin — Parity Wallet explicado (2017): https://www.openzeppelin.com/news/on-the-parity-wallet-multisig-hack-405a8c12e8f7
- Parity — post-mortem da biblioteca (2017): https://medium.com/paritytech/a-postmortem-on-the-parity-multi-sig-library-self-destruct-63daca3a4cf7
