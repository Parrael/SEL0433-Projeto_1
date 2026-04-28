; Sistema de Dosagem Rotativa
; Felipe Maitan - 13748652
; Raphael Parra - 15554782
;
; P1          : Display de 7 segmentos, anodo comum
; P2.0        : Chave de sentido de rotacao
; P3.0 e P3.1 : Saidas de controle do motor DC
; P3.5 / T1   : Entrada do sensor de voltas

VOLTAS EQU 30H

        ORG 0000H
        LJMP INICIO

        ORG 001BH
        LJMP ISR_TIMER1

        ORG 0030H

INICIO:
        MOV SP, #60H             ; Afasta a pilha das variaveis usadas na RAM

        SETB P2.0                ; Configura P2.0 como entrada
        MOV C, P2.0              ; Le a posicao inicial da chave
        MOV F0, C                ; Guarda o sentido inicial em F0

        CALL ATUALIZA_MOTOR      ; Liga o motor no sentido inicial

        MOV TMOD, #60H           ; Timer 1 em modo contador, modo 2
        MOV IE, #88H             ; Habilita interrupcoes globais e do Timer 1

        CALL REINICIA_CONTAGEM   ; Zera a contagem e inicia o contador

MAIN_LOOP:
        CALL VERIFICA_CHAVE      ; Verifica se o operador mudou o sentido
        CALL ATUALIZA_DISPLAY    ; Mostra as voltas e o sentido no display
        SJMP MAIN_LOOP

VERIFICA_CHAVE:
        MOV C, P2.0              ; Le novamente a chave

        JB F0, F0_ESTAVA_1       ; Se F0 = 1, compara com chave em 1

F0_ESTAVA_0:
        JNC CHAVE_IGUAL          ; Se F0 = 0 e chave = 0, nao mudou
        MOV F0, C                ; Atualiza o sentido salvo
        CALL MUDA_DIRECAO
        RET

F0_ESTAVA_1:
        JC CHAVE_IGUAL           ; Se F0 = 1 e chave = 1, nao mudou
        MOV F0, C                ; Atualiza o sentido salvo
        CALL MUDA_DIRECAO
        RET

CHAVE_IGUAL:
        RET

MUDA_DIRECAO:
        CLR P3.0                 ; Para o motor antes de trocar o sentido
        CLR P3.1
        CALL REINICIA_CONTAGEM   ; Zera as voltas ao mudar o sentido
        CALL ATUALIZA_MOTOR      ; Liga o motor no novo sentido
        RET

ATUALIZA_MOTOR:
        JB F0, SENTIDO_1         ; Escolhe o sentido de acordo com F0

SENTIDO_0:
        CLR P3.0
        SETB P3.1
        RET

SENTIDO_1:
        SETB P3.0
        CLR P3.1
        RET

REINICIA_CONTAGEM:
        CLR TR1                  ; Para o Timer 1 para recarregar com seguranca
        MOV VOLTAS, #00H         ; Zera a variavel de voltas
        MOV TH1, #0FFH           ; Recarrega para gerar overflow no proximo pulso
        MOV TL1, #0FFH
        CLR TF1                  ; Limpa a flag de overflow
        SETB TR1                 ; Reinicia a contagem externa
        RET

ISR_TIMER1:
        PUSH 0E0H                ; Salva ACC
        PUSH 0D0H                ; Salva PSW

        INC VOLTAS               ; Cada interrupcao representa uma volta
        MOV A, VOLTAS
        CJNE A, #10, FIM_ISR_TIMER1
        CALL REINICIA_CONTAGEM   ; Ao chegar em 10, volta para 0

FIM_ISR_TIMER1:
        CLR TF1
        POP 0D0H                 ; Recupera PSW
        POP 0E0H                 ; Recupera ACC
        RETI

ATUALIZA_DISPLAY:
        MOV A, VOLTAS
        MOV DPTR, #TABELA_7SEG   ; Aponta para a tabela de conversao
        MOVC A, @A+DPTR          ; Busca o padrao do numero em memoria de programa
        CALL APLICA_PONTO        ; Ajusta o ponto decimal conforme o sentido
        MOV P1, A                ; Envia o valor ao display
        RET

APLICA_PONTO:
        JB F0, PONTO_LIGADO

PONTO_DESLIGADO:
        SETB ACC.7               ; Em anodo comum, 1 apaga o ponto
        RET

PONTO_LIGADO:
        CLR ACC.7                ; Em anodo comum, 0 acende o ponto
        RET

TABELA_7SEG:
        DB 0C0H                  ; 0
        DB 0F9H                  ; 1
        DB 0A4H                  ; 2
        DB 0B0H                  ; 3
        DB 099H                  ; 4
        DB 092H                  ; 5
        DB 082H                  ; 6
        DB 0F8H                  ; 7
        DB 080H                  ; 8
        DB 090H                  ; 9

        END
