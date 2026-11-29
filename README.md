# Catálogo de padrões de vulnerabilidade em smart contracts

Material público de apoio para revisão defensiva de contratos. **Não é uma auditoria completa** e não substitui uma. Nenhum arquivo traz passo a passo de ataque.

## Autor

**Gilvan Junior** — auditor de smart contracts, bug bounty, tokenização de ativos reais (RWA) e OSINT.

Contato: 

## O que tem neste repositório

Sete fichas, uma para cada padrão conhecido. Todas seguem a mesma ordem:

1. descrição da falha, em linguagem simples;
2. como reconhecer no código (sinais e buscas);
3. trecho vulnerável de referência pública, citado com link e crédito;
4. patch de proteção em Solidity;
5. fontes públicas para conferir.

| # | Padrão | Arquivo |
| --- | --- | --- |
| 1 | Reentrância | [catalogo/01-reentrancia.md](catalogo/01-reentrancia.md) |
| 2 | Proxy e upgrade | [catalogo/02-proxy-upgrade.md](catalogo/02-proxy-upgrade.md) |
| 3 | Backdoor de admin | [catalogo/03-backdoor-admin.md](catalogo/03-backdoor-admin.md) |
| 4 | Manipulação de oráculo | [catalogo/04-manipulacao-oraculo.md](catalogo/04-manipulacao-oraculo.md) |
| 5 | Timestamp e número do bloco | [catalogo/05-timestamp-bloco.md](catalogo/05-timestamp-bloco.md) |
| 6 | Controle de acesso | [catalogo/06-controle-de-acesso.md](catalogo/06-controle-de-acesso.md) |
| 7 | Overflow e underflow | [catalogo/07-overflow-underflow.md](catalogo/07-overflow-underflow.md) |
| 8 | Verificação de conta genuína (Wormhole) | *em preparação* |
| 9 | Bundler ERC-4337 | *em preparação* |

## Testes Foundry

Os patches dos módulos 2 a 7 têm testes automatizados na pasta [foundry/](foundry/). Veja o [README dessa pasta](foundry/README.md) para instalar e rodar (`forge test`). São 12 testes; todos precisam passar.

## Licença

- Textos (descrições e explicações): [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/deed.pt) — compartilhe e adapte com crédito a Gilvan Junior, sem uso comercial.
- Patches e exemplos ilustrativos em Solidity escritos por Gilvan Junior: licença **MIT** (veja [LICENSE](LICENSE)).
- Trechos de terceiros (por exemplo, amostras do [SWC Registry](https://github.com/SmartContractSecurity/SWC-registry), MIT) continuam com a licença original. O crédito e o link vão em cada ficha.

## Avisos

- Este material é apoio para um programa interno de revisão. Não garante que todos os problemas serão encontrados e é fornecido “como está”, sem garantias.
- Use apenas em código seu, público ou autorizado. Nunca peça nem envie seed phrase ou chave privada.

Autor: Gilvan Junior — 
