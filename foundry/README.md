# Testes Foundry do catálogo

Esta pasta testa, no Foundry, os patches defensivos dos módulos 2 a 7 do [catálogo](../catalogo/).

Os testes só conferem se a correção segura se comporta como o esperado. Não há passo a passo de ataque.

## O que você precisa

- Foundry (Forge 1.10.1 ou compatível). Instalação: https://book.getfoundry.sh/getting-started/installation
- Git, para baixar as bibliotecas (OpenZeppelin 5.7.0 e forge-std)

O compilador Solidity usado é o 0.8.24, já definido no `foundry.toml`.

## Como rodar

Na raiz deste repositório:

```bash
git submodule update --init --recursive
cd foundry
forge build
forge test
```

Se as bibliotecas ainda não estiverem na pasta `lib/`, instale assim (as versões já estão no `foundry.lock`):

```bash
cd foundry
forge install
forge build
forge test
```

São 12 testes, dois por módulo (um exemplo frágil e um patch seguro):

| Módulo | Teste |
| --- | --- |
| 2. Proxy e upgrade | `test/02_Proxy.t.sol` |
| 3. Backdoor de admin | `test/03_Backdoor.t.sol` |
| 4. Oráculo | `test/04_Oracle.t.sol` |
| 5. Timestamp | `test/05_Timestamp.t.sol` |
| 6. Controle de acesso | `test/06_AccessControl.t.sol` |
| 7. Overflow | `test/07_Overflow.t.sol` |

A interface pública do Chainlink (`AggregatorV3Interface`) está incluída em `lib/chainlink-interface/`. As outras dependências vêm por submodule e não devem ser commitadas como cópia.

## Avisos

- Use só em código seu, público ou autorizado.
- Nunca peça nem envie seed phrase ou chave privada.
- Este material é apoio de estudo. Não é uma auditoria completa.
