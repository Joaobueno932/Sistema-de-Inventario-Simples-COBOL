       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVENTORY-SYSTEM.
       AUTHOR. DESENVOLVEDOR.
       DATE-WRITTEN. 2025-01-08.
       
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ITEM-MASTER ASSIGN TO "ITEMS.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IM-ITEM-ID
               FILE STATUS IS WS-FILE-STATUS.
           SELECT TRANSACTION-FILE ASSIGN TO "TRANSACTIONS.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT INVENTORY-LOG ASSIGN TO "INVENTORY_LOG.RPT"
               ORGANIZATION IS LINE SEQUENTIAL.
       
       DATA DIVISION.
       FILE SECTION.
       FD ITEM-MASTER.
       01 ITEM-MASTER-RECORD.
           05 IM-ITEM-ID         PIC X(10).
           05 IM-ITEM-NAME       PIC X(30).
           05 IM-QUANTITY-ON-HAND PIC 9(5).
           05 IM-UNIT-PRICE      PIC 9(5)V99.
       
       FD TRANSACTION-FILE.
       01 TRANSACTION-RECORD.
           05 TR-ITEM-ID         PIC X(10).
           05 TR-TYPE            PIC X(1).  *> I=IN, O=OUT
           05 TR-QUANTITY        PIC 9(5).
           05 TR-DESCRIPTION     PIC X(30).
       
       FD INVENTORY-LOG.
       01 LOG-LINE             PIC X(132).
       
       WORKING-STORAGE SECTION.
       01 WS-EOF-TRANSACTION   PIC X VALUE 'N'.
       01 WS-FILE-STATUS       PIC X(2).
           88 FS-SUCCESS           VALUE "00".
           88 FS-NOT-FOUND         VALUE "23".
           88 FS-DUPLICATE-KEY     VALUE "22".
       
       01 WS-CHOICE            PIC 9.
       01 WS-ITEM-ID-INPUT     PIC X(10).
       
       01 WS-LOG-HEADER.
           05 FILLER             PIC X(40) VALUE SPACES.
           05 FILLER             PIC X(30) VALUE "LOG DO SISTEMA DE INVENTARIO".
           05 FILLER             PIC X(62) VALUE SPACES.
       
       01 WS-LOG-DETAIL.
           05 LD-ITEM-ID         PIC X(10).
           05 FILLER             PIC X(2) VALUE SPACES.
           05 LD-TYPE            PIC X(1).
           05 FILLER             PIC X(2) VALUE SPACES.
           05 LD-QUANTITY        PIC ZZZZ9.
           05 FILLER             PIC X(2) VALUE SPACES.
           05 LD-DESCRIPTION     PIC X(30).
           05 FILLER             PIC X(2) VALUE SPACES.
           05 LD-STATUS          PIC X(10).
           05 FILLER             PIC X(2) VALUE SPACES.
           05 LD-MESSAGE         PIC X(40).
       
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM INITIALIZE-PROGRAM.
           
           PERFORM UNTIL WS-CHOICE = 5
               PERFORM DISPLAY-MENU
               ACCEPT WS-CHOICE
               EVALUATE WS-CHOICE
                   WHEN 1 PERFORM ADD-ITEM
                   WHEN 2 PERFORM UPDATE-ITEM
                   WHEN 3 PERFORM VIEW-ITEM
                   WHEN 4 PERFORM PROCESS-TRANSACTIONS
                   WHEN 5 DISPLAY "SAINDO..."
                   WHEN OTHER DISPLAY "OPCAO INVALIDA. TENTE NOVAMENTE."
               END-EVALUATE
           END-PERFORM.
           
           PERFORM FINALIZE-PROGRAM.
           STOP RUN.
       
       INITIALIZE-PROGRAM.
           OPEN I-O ITEM-MASTER.
           IF NOT FS-SUCCESS
               DISPLAY "ARQUIVO MESTRE DE ITENS NAO ENCONTRADO. CRIANDO ARQUIVO..."
               PERFORM CREATE-ITEM-MASTER-FILE
           END-IF.
           OPEN OUTPUT INVENTORY-LOG.
           MOVE WS-LOG-HEADER TO LOG-LINE.
           WRITE LOG-LINE.
           MOVE SPACES TO LOG-LINE.
           WRITE LOG-LINE.
       
       CREATE-ITEM-MASTER-FILE.
           CLOSE ITEM-MASTER.
           OPEN OUTPUT ITEM-MASTER.
           CLOSE ITEM-MASTER.
           OPEN I-O ITEM-MASTER.
           DISPLAY "ARQUIVO MESTRE DE ITENS CRIADO COM SUCESSO.".
       
       DISPLAY-MENU.
           DISPLAY "\n--- SISTEMA DE INVENTARIO ---"
           DISPLAY "1. ADICIONAR ITEM"
           DISPLAY "2. ATUALIZAR ITEM"
           DISPLAY "3. CONSULTAR ITEM"
           DISPLAY "4. PROCESSAR TRANSACOES (ARQUIVO)"
           DISPLAY "5. SAIR"
           DISPLAY "----------------------------------"
           DISPLAY "DIGITE SUA OPCAO: ".
       
       ADD-ITEM.
           DISPLAY "\n--- ADICIONAR ITEM ---"
           DISPLAY "ID DO ITEM (10 CARACTERES): ".
           ACCEPT IM-ITEM-ID.
           
           READ ITEM-MASTER INVALID KEY
               IF FS-NOT-FOUND
                   DISPLAY "NOME DO ITEM: ".
                   ACCEPT IM-ITEM-NAME.
                   DISPLAY "QUANTIDADE INICIAL: ".
                   ACCEPT IM-QUANTITY-ON-HAND.
                   DISPLAY "PRECO UNITARIO (ex: 123.45 -> 12345): ".
                   ACCEPT IM-UNIT-PRICE.
                   WRITE ITEM-MASTER-RECORD
                       INVALID KEY DISPLAY "ERRO AO GRAVAR ITEM: " WS-FILE-STATUS
                       NOT INVALID KEY DISPLAY "ITEM ADICIONADO COM SUCESSO."
                   END-WRITE
               ELSE
                   DISPLAY "ERRO AO LER ITEM: " WS-FILE-STATUS
               END-IF
           NOT INVALID KEY
               DISPLAY "ERRO: ID DO ITEM JA EXISTE."
           END-READ.
       
       UPDATE-ITEM.
           DISPLAY "\n--- ATUALIZAR ITEM ---"
           DISPLAY "ID DO ITEM A SER ATUALIZADO: ".
           ACCEPT IM-ITEM-ID.
           
           READ ITEM-MASTER INVALID KEY
               DISPLAY "ITEM NAO ENCONTRADO."
           NOT INVALID KEY
               DISPLAY "ITEM ATUAL:"
               PERFORM DISPLAY-ITEM-DETAILS
               DISPLAY "NOVO NOME (ENTER PARA MANTER: " IM-ITEM-NAME "): ".
               ACCEPT IM-ITEM-NAME.
               DISPLAY "NOVA QUANTIDADE (ENTER PARA MANTER: " IM-QUANTITY-ON-HAND "): ".
               ACCEPT IM-QUANTITY-ON-HAND.
               DISPLAY "NOVO PRECO UNITARIO (ENTER PARA MANTER: " IM-UNIT-PRICE "): ".
               ACCEPT IM-UNIT-PRICE.
               REWRITE ITEM-MASTER-RECORD
                   INVALID KEY DISPLAY "ERRO AO ATUALIZAR ITEM: " WS-FILE-STATUS
                   NOT INVALID KEY DISPLAY "ITEM ATUALIZADO COM SUCESSO."
               END-REWRITE
           END-READ.
       
       VIEW-ITEM.
           DISPLAY "\n--- CONSULTAR ITEM ---"
           DISPLAY "ID DO ITEM: ".
           ACCEPT IM-ITEM-ID.
           
           READ ITEM-MASTER INVALID KEY
               DISPLAY "ITEM NAO ENCONTRADO."
           NOT INVALID KEY
               PERFORM DISPLAY-ITEM-DETAILS
           END-READ.
       
       PROCESS-TRANSACTIONS.
           OPEN INPUT TRANSACTION-FILE.
           IF WS-FILE-STATUS NOT = "00"
               DISPLAY "ERRO AO ABRIR ARQUIVO DE TRANSACOES: " WS-FILE-STATUS
               CLOSE TRANSACTION-FILE
               EXIT PARAGRAPH
           END-IF.
           
           MOVE 'N' TO WS-EOF-TRANSACTION.
           PERFORM UNTIL WS-EOF-TRANSACTION = 'Y'
               READ TRANSACTION-FILE
                   AT END MOVE 'Y' TO WS-EOF-TRANSACTION
                   NOT AT END PERFORM PROCESS-SINGLE-TRANSACTION
               END-READ
           END-PERFORM.
           CLOSE TRANSACTION-FILE.
           DISPLAY "PROCESSAMENTO DE TRANSACOES CONCLUIDO.".
       
       PROCESS-SINGLE-TRANSACTION.
           MOVE TR-ITEM-ID TO LD-ITEM-ID.
           MOVE TR-TYPE TO LD-TYPE.
           MOVE TR-QUANTITY TO LD-QUANTITY.
           MOVE TR-DESCRIPTION TO LD-DESCRIPTION.
           
           MOVE TR-ITEM-ID TO IM-ITEM-ID.
           READ ITEM-MASTER INVALID KEY
               MOVE "FALHA" TO LD-STATUS
               MOVE "ITEM NAO ENCONTRADO" TO LD-MESSAGE
               PERFORM WRITE-LOG-DETAIL
           NOT INVALID KEY
               EVALUATE TR-TYPE
                   WHEN 'I' *> IN - Entrada de estoque
                       ADD TR-QUANTITY TO IM-QUANTITY-ON-HAND
                       MOVE "SUCESSO" TO LD-STATUS
                       MOVE "ENTRADA DE ESTOQUE" TO LD-MESSAGE
                   WHEN 'O' *> OUT - Saída de estoque
                       IF IM-QUANTITY-ON-HAND >= TR-QUANTITY
                           SUBTRACT TR-QUANTITY FROM IM-QUANTITY-ON-HAND
                           MOVE "SUCESSO" TO LD-STATUS
                           MOVE "SAIDA DE ESTOQUE" TO LD-MESSAGE
                       ELSE
                           MOVE "FALHA" TO LD-STATUS
                           MOVE "QUANTIDADE INSUFICIENTE" TO LD-MESSAGE
                       END-IF
                   WHEN OTHER
                       MOVE "FALHA" TO LD-STATUS
                       MOVE "TIPO DE TRANSACAO INVALIDO" TO LD-MESSAGE
               END-EVALUATE.
               
               REWRITE ITEM-MASTER-RECORD
                   INVALID KEY DISPLAY "ERRO REWRITE: " WS-FILE-STATUS
               END-REWRITE.
               PERFORM WRITE-LOG-DETAIL.
           END-READ.
       
       WRITE-LOG-DETAIL.
           MOVE WS-LOG-DETAIL TO LOG-LINE.
           WRITE LOG-LINE.
       
       DISPLAY-ITEM-DETAILS.
           DISPLAY "ID: " IM-ITEM-ID
           DISPLAY "NOME: " IM-ITEM-NAME
           DISPLAY "QUANTIDADE EM ESTOQUE: " IM-QUANTITY-ON-HAND
           DISPLAY "PRECO UNITARIO: " IM-UNIT-PRICE.
       
       FINALIZE-PROGRAM.
           CLOSE ITEM-MASTER.
           CLOSE INVENTORY-LOG.
           DISPLAY "SISTEMA DE INVENTARIO ENCERRADO."


