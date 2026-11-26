# Teste Baseado em Modelos (MBT) em Haskell — Porta com Tranca

**Fatec Rubens Lara (Baixada Santista)**
**Disciplina:** Tópicos Especiais em Informática — Haskell
**Professor:** Felipe Canarozzo
**Tema:** 3.6 — Teste Baseado em Modelos (Model-Based Testing — MBT)

**Integrantes:**
- Eduardo Silva Souza
- Manoel Justino de Souza Netto
- Yuri Cicconi Bianchi

---

## Descrição do exemplo prático

Modelamos uma **porta com tranca** como uma **Máquina de Estados Finita (FSM)** com 3 estados
(`Aberta`, `Fechada`, `Trancada`) e 4 eventos (`Abrir`, `Fechar`, `Trancar`, `Destrancar`).
O modelo diz, para cada par (estado, evento), qual deve ser o próximo estado e a saída
(`Ok` ou `Recusado`). Ele funciona como **oráculo**: a resposta certa.

A partir **só do modelo**, um **gerador** cria casos de teste automaticamente usando
**dois critérios de cobertura**:

1. **Cobertura de estados** — todo estado é visitado por pelo menos um teste (2 testes).
2. **Cobertura de transições** — todo par (estado, evento) é exercitado, inclusive as ações
   que devem ser recusadas (12 testes).

Um **executor** roda cada teste no modelo e no **Sistema Sob Teste (SUT)**, passo a passo,
e dá o veredito: `PASSOU` ou `FALHOU` (com o passo em que divergiu).

Existem dois SUTs: um **correto** e um **com bug proposital** — ele deixa *trancar a porta
quando ela está aberta*. Resultado da demonstração:

| Critério                | SUT correto      | SUT com bug                         |
|-------------------------|------------------|-------------------------------------|
| Cobertura de estados    | 2/2 passaram     | 2/2 passaram (**bug não detectado**) |
| Cobertura de transições | 12/12 passaram   | 11/12 — **bug detectado no passo 2 do teste 3** |

Isso mostra, na prática, que **o critério de cobertura escolhido decide quais defeitos o MBT
consegue encontrar**.

---

## Modelo (FSM)

```mermaid
stateDiagram-v2
    [*] --> Fechada
    Fechada --> Aberta : Abrir / Ok
    Aberta --> Fechada : Fechar / Ok
    Fechada --> Trancada : Trancar / Ok
    Trancada --> Fechada : Destrancar / Ok
    Aberta --> Aberta : Abrir, Trancar, Destrancar / Recusado
    Fechada --> Fechada : Fechar, Destrancar / Recusado
    Trancada --> Trancada : Abrir, Fechar, Trancar / Recusado
```

### Tabela de transições

| Estado atual | Evento     | Próximo estado | Saída esperada |
|--------------|------------|----------------|----------------|
| Aberta       | Abrir      | Aberta         | Recusado       |
| Aberta       | Fechar     | **Fechada**    | **Ok**         |
| Aberta       | Trancar    | Aberta         | Recusado ← *o SUT bugado erra aqui* |
| Aberta       | Destrancar | Aberta         | Recusado       |
| Fechada      | Abrir      | **Aberta**     | **Ok**         |
| Fechada      | Fechar     | Fechada        | Recusado       |
| Fechada      | Trancar    | **Trancada**   | **Ok**         |
| Fechada      | Destrancar | Fechada        | Recusado       |
| Trancada     | Abrir      | Trancada       | Recusado       |
| Trancada     | Fechar     | Trancada       | Recusado       |
| Trancada     | Trancar    | Trancada       | Recusado       |
| Trancada     | Destrancar | **Fechada**    | **Ok**         |

Estado inicial: **Fechada**.

---

## Estrutura dos arquivos

| Arquivo       | Bloco do MBT                         | O que contém |
|---------------|--------------------------------------|--------------|
| `Modelo.hs`   | 1. Modelo formal (FSM) / oráculo     | Tipos `Estado`, `Evento`, `Saida`; função `modelo` |
| `Sut.hs`      | 2. Sistema Sob Teste                 | `sutCorreto` e `sutBugado` |
| `Gerador.hs`  | 3. Gerador de casos de teste         | `testesEstados`, `testesTransicoes` e medição de cobertura |
| `Executor.hs` | 4. Executor / verificador            | `Veredito`, `executar`, `mostrarVeredito` |
| `Demo.hs`     | Integração                           | `relatorio` e `demo` |

Só usa o `Prelude` padrão: sem bibliotecas externas, sem Cabal/Stack.

---

## Como executar (GHCi)

1. Instale o GHC (9.6 ou mais novo), por exemplo pelo [GHCup](https://www.haskell.org/ghcup/).
2. Abra o terminal **dentro da pasta do projeto** e rode:

```
ghci
```

3. Dentro do GHCi, carregue a demonstração (ela carrega os outros módulos sozinha):

```
:l Demo.hs
```

4. Rode a demonstração completa:

```
demo
```

### Outros comandos úteis

```
modelo Aberta Trancar                   -- oráculo:   (Aberta,Recusado)
sutBugado Aberta Trancar                -- SUT bugado: (Trancada,Ok)
testesEstados                           -- [[Abrir],[Trancar]]
testesTransicoes                        -- os 12 testes gerados
executar sutCorreto [Abrir, Trancar]    -- Passou
executar sutBugado  [Abrir, Trancar]    -- Falhou 2 Trancar (Aberta,Recusado) (Trancada,Ok)
paresCobertos testesEstados             -- só 2 dos 12 pares
```

Para sair do GHCi: `:q`. Se editar um arquivo, recarregue com `:r`.
