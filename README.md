# Sistema de Inventário Simples – COBOL

## Visão Geral

Este projeto implementa um sistema básico de inventário em COBOL.
Permite gerenciar itens em estoque com funções para cadastro, atualização, consulta e processamento automático de entradas e saídas a partir de um arquivo de transações.

## Funcionalidades

* **Adicionar item** com ID, nome, quantidade inicial e preço unitário
* **Atualizar item** (nome, quantidade, preço)
* **Consultar item** por ID
* **Processar transações em lote** de entrada (`I`) e saída (`O`)
* **Validar saídas** garantindo estoque suficiente
* **Gerar log** (`INVENTORY_LOG.RPT`) com o resultado de cada transação

## Estrutura de Arquivos

* `INVENTORY.COB` – Código-fonte do programa
* `ITEMS.DAT` – Arquivo mestre indexado de itens
* `TRANSACTIONS.DAT` – Arquivo de transações a processar
* `INVENTORY_LOG.RPT` – Log das transações processadas

## Formato dos arquivos

### `ITEMS.DAT`

* ID do item – `PIC X(10)` (chave primária)
* Nome – `PIC X(30)`
* Quantidade – `PIC 9(5)`
* Preço unitário – `PIC 9(5)V99`

### `TRANSACTIONS.DAT`

* Posições 1–10: ID do item
* Posição 11: Tipo (`I` = entrada, `O` = saída)
* Posições 12–16: Quantidade
* Posições 17–46: Descrição

## Como Executar

**Pré-requisito:** compilador COBOL (ex.: GnuCOBOL)

1. Entre na pasta do projeto:

   ```bash
   cd cobol_projects/simple_inventory_system
   ```
2. Crie o `TRANSACTIONS.DAT` no formato indicado.
3. Compile:

   ```bash
   cobc -x INVENTORY.COB
   ```
4. Execute:

   ```bash
   ./INVENTORY
   ```
5. No menu, escolha:

   * Adicionar item
   * Atualizar item
   * Consultar item
   * Processar transações em lote
6. Confira o log em `INVENTORY_LOG.RPT`.

## Habilidades demonstradas

* Manipulação de arquivos indexados
* Menu interativo via terminal
* Processamento e validação de transações
* Geração de logs para auditoria
* Tratamento de erros com `INVALID KEY` e `FILE STATUS`
* Controle de fluxo com `EVALUATE`, `IF` e `PERFORM`