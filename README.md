
# Projeto 1: Sistema de Dosagem Rotativa

**Disciplina:** SEL0433 - Aplicação de Microprocessadores  
**Entrega:** Entrega Final  
**Simulador:** EdSim51  
**Microcontrolador:** 8051  

## Integrantes

- Felipe Maitan - 13748652
- Raphael Parra - 15554782

## Objetivo do Projeto

Este projeto implementa, em Assembly para 8051, o controle de um sistema de dosagem rotativa acionado por motor DC.

A ideia do sistema é simular um dosador usado em uma linha de produção de parafusos. O motor deve girar e liberar uma quantidade fixa de material a cada ciclo de 10 voltas. Durante o funcionamento, o sistema conta as voltas do motor, mostra a contagem em um display de 7 segmentos e permite inverter o sentido de rotação por meio de uma chave.

Quando o sentido de rotação é alterado, a contagem é zerada. Além disso, o ponto decimal do display é usado como indicação visual do sentido atual do motor.

## Mapeamento de Hardware

| Pino / Porta | Função |
|---|---|
| P1.0 a P1.6 | Segmentos do display de 7 segmentos |
| P1.7 | Ponto decimal do display |
| P2.0 | Chave SW usada para definir o sentido de rotação |
| P3.0 | Controle do motor DC em um sentido |
| P3.1 | Controle do motor DC no sentido oposto |
| P3.5 / T1 | Entrada dos pulsos do sensor de voltas |

O display considerado é do tipo **ânodo comum**. Portanto, um segmento acende quando o respectivo bit está em nível lógico 0 e apaga quando está em nível lógico 1.

## Funcionamento Geral

O programa inicia configurando a chave de sentido, o estado inicial do motor, o Timer 1 e a interrupção associada ao Timer 1.

A chave conectada em `P2.0` define o sentido de rotação. O estado atual dessa chave é armazenado na flag `F0`.

No laço principal, o programa executa duas tarefas principais:

1. Verifica se houve mudança na chave de sentido.
2. Atualiza o display de 7 segmentos com a contagem atual.

A contagem de voltas em si ocorre por interrupção.

## Contagem de Voltas com Timer 1

O Timer 1 foi configurado como contador de eventos externos no pino `T1/P3.5`.

No código, o Timer 1 é configurado no modo 2, com recarga automática de 8 bits. Os registradores `TH1` e `TL1` recebem o valor `FFH`. Dessa forma, cada pulso externo recebido no pino `T1` causa overflow no Timer 1 e gera uma interrupção.

A rotina de interrupção incrementa a variável `VOLTAS`, armazenada na RAM interna. Quando essa variável chega ao valor 10, a rotina chama a subrotina que reinicia a contagem, fazendo o ciclo voltar para 0.

Com isso, o display sempre mostra apenas os valores de 0 a 9.

## Mudança de Sentido do Motor

O sentido do motor é definido pelas saídas `P3.0` e `P3.1`.

Quando `F0 = 1`, o motor gira em um sentido:

```asm
SETB P3.0
CLR P3.1
```

Quando `F0 = 0`, o motor gira no sentido oposto:

```asm
CLR P3.0
SETB P3.1
```

A subrotina de verificação da chave compara o estado atual de `P2.0` com o valor armazenado em `F0`. Se os dois forem diferentes, significa que o operador mudou a posição da chave. Nesse caso, o programa atualiza `F0`, muda as saídas do motor e reinicia a contagem de voltas.

## Display de 7 Segmentos

Para exibir os números de 0 a 9, foi criada uma tabela em memória de programa com os códigos correspondentes ao display de 7 segmentos de ânodo comum.

A variável `VOLTAS` é usada como índice dessa tabela. O programa carrega o endereço da tabela em `DPTR` e usa a instrução:

```asm
MOVC A, @A+DPTR
```

Essa instrução busca, na memória de programa, o padrão de segmentos correspondente ao número atual de voltas.

## Indicação de Sentido pelo Ponto Decimal

O ponto decimal do display é controlado pelo bit `P1.7`.

Como o display é de ânodo comum:

- `P1.7 = 0` acende o ponto decimal.
- `P1.7 = 1` apaga o ponto decimal.

No projeto, foi adotada a seguinte convenção:

| Estado de F0 | Ponto decimal | Sentido |
|---|---|---|
| F0 = 1 | Aceso | Sentido 1 |
| F0 = 0 | Apagado | Sentido 0 |

Assim, o display mostra simultaneamente o número de voltas e o sentido atual do motor.

## Como Executar no EdSim51

1. Abrir o EdSim51.
2. Carregar o arquivo `.asm` do projeto.
3. Compilar o código.
4. Executar a simulação.
5. Usar a chave ligada ao pino `P2.0` para alterar o sentido do motor.
6. Gerar pulsos no pino `P3.5/T1` para simular as voltas do motor.
7. Observar a contagem no display de 7 segmentos.
8. Verificar que o ponto decimal muda conforme o sentido de rotação.

## Imagens

### Estado Inicial

![Print Estado Inicial](images/estado_inicial.png)

**Figura 1:** Estado inicial do sistema, com contador zerado e motor em um dos sentidos.

### Contagem de Voltas

![Print Contagem](images/contagem.png)

**Figura 2:** Display exibindo uma contagem entre 0 e 9.

### Mudança de Sentido

![Inversao de Sentido](images/inversao_sentido.png)

**Figura 3:** Mudança de sentido do motor com reinício da contagem e alteração do ponto decimal.
