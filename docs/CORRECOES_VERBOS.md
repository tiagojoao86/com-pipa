# Correções da conjugação de verbos (revisão de português)

Este documento lista as correções que saíram da revisão linguística de `VERBOS_REVISAO.md`. Esse arquivo é gerado por `app/tool/verbos_revisao.dart` a partir do código do app. **As correções devem ser feitas no código-fonte das conjugações, não no .md gerado.** Depois de aplicar as correções, gere o relatório de novo e confira o resultado.

O resto da lista foi revisado e está correto (norma-padrão do português do Brasil, Acordo Ortográfico vigente). **Não altere nenhuma outra forma.**

Prioridade:
1. **Obrigatório:** erro de português. Corrija.
2. **Obrigatório (dados):** duplicatas. Remova.
3. **Decisão pendente:** não aplique sem confirmação do responsável. Prepare a mudança e pergunte.
4. **Informativo:** não exige mudança no código.

---

## 1. Obrigatório: erro de português

### 1.1 Particípio de `encobrir`

| Verbo | Campo | Forma atual (errada) | Forma correta |
|---|---|---|---|
| encobrir | particípio | `encobrido` | `encoberto` |

Motivo: *encobrir* segue *cobrir* e *descobrir* (*coberto*, *descoberto*). Se o código tem uma regra ou lista de particípios irregulares que já cobre `cobrir`/`descobrir`, inclua `encobrir` nela, em vez de criar uma exceção isolada.

Resultado esperado:
```
Gerúndio: encobrindo · particípio: encoberto
```

---

## 2. Obrigatório (dados): verbos duplicados

Estes verbos aparecem em duas categorias, com conteúdo idêntico. Cada um deve ficar em **uma** categoria só, para não gerar registros duplicados no banco de dados.

| Verbo | Aparece em | Manter em | Remover de |
|---|---|---|---|
| construir | "Regulares (amostra…)" e "Irregulares" | **Irregulares** (tem alternância ó: *constróis*, *constrói*, *constroem*) | Regulares |
| cobrir | "Presente com o → u" e "Particípio irregular" | **Presente com o → u** | Particípio irregular |
| descobrir | "Presente com o → u" e "Particípio irregular" | **Presente com o → u** | Particípio irregular |

Observação: se a estrutura do código exige que o verbo fique nas duas listas (por exemplo, uma lista controla o presente e a outra o particípio), **não quebre a conjugação**. Nesse caso, o que precisa ser corrigido é a geração do relatório e a exportação para o banco, para que cada verbo saia uma vez só. Confirme que as conjugações continuam idênticas depois da mudança.

---

## 3. Decisão pendente (não aplicar sem confirmação)

### 3.1 Futuro do verbo `ir`

Hoje o futuro de todos os verbos é gerado como "vou + infinitivo". No caso de *ir*, isso produz `vou ir`, `vais ir`, `vai ir`, `vamos ir`, `vão ir`. Essa forma é comum na fala, mas a norma-padrão a considera redundante.

Opções (o responsável escolhe uma):

| Opção | eu | tu | você / ele | nós | eles |
|---|---|---|---|---|---|
| A. Manter como está (registro oral) | vou ir | vais ir | vai ir | vamos ir | vão ir |
| B. Futuro simples (norma-padrão) | irei | irás | irá | iremos | irão |
| C. Presente com valor de futuro | vou | vais | vai | vamos | vão |

Se for aprovada a opção B ou C, implemente como **exceção apenas para `ir`**. A regra "vou + verbo" continua valendo para todos os outros verbos, inclusive os derivados de *vir* (`vou vir`, `vou intervir` etc. estão corretos).

### 3.2 Particípios duplos (verbos abundantes)

Estes verbos têm dois particípios. Pela norma, a forma **regular** acompanha *ter/haver* e a **irregular** acompanha *ser/estar*. A lista atual guarda só a irregular.

| Verbo | Regular (com ter/haver) | Irregular (com ser/estar), forma atual |
|---|---|---|
| aceitar | aceitado | aceito |
| acender | acendido | aceso |
| prender | prendido | preso |
| soltar | soltado | solto |
| limpar | limpado | limpo |
| eleger | elegido | eleito |
| imprimir | imprimido | impresso |
| entregar | entregado | entregue |
| morrer | morrido | morto |
| bendizer | bendizido | bendito |
| maldizer | maldizido | maldito |

Antes de mudar, verifique **onde o app usa o particípio**:
- **Só com ser/estar, ou como adjetivo** ("a luz está acesa"): a forma atual está correta. Nada a fazer.
- **Também em tempos compostos com ter/haver** ("eu tinha acendido"): proponha ao responsável um segundo campo (por exemplo, `participioRegular`) e use-o nas construções com *ter/haver*.

**Não** mude `ganhar` (ganho), `gastar` (gasto) e `pagar` (pago): no português do Brasil, essas formas irregulares são aceitas com qualquer auxiliar.

---

## 4. Informativo (sem mudança obrigatória no código)

- **Verbos pronominais:** `ater` é usado quase sempre como *ater-se* ("ele se atém aos fatos"), e `despedir` é mais comum como *despedir-se*. Se o app tiver suporte a verbos pronominais, considere marcá-los. A conjugação atual está correta.
- **Variantes aceitas, sem mudança:** `entupir` também aceita *entupes*, *entupe*, *entupem*. `construir`/`destruir` também aceitam *construis*, *construi*, *construem*. As formas atuais estão corretas.
- **Formas que parecem erro, mas estão certas (não "corrigir"):**
  - `valido` (particípio de *valer*), sem acento. *Válido* é adjetivo.
  - `pôde` (passado) × `pode` (presente).
  - `convindo`, `intervindo`, `provindo`, `sobrevindo`, `advindo`: nos derivados de *vir*, o particípio é igual ao gerúndio.
  - `veem`, `leem`, `creem`, `preveem`, `reveem`, `anteveem`: sem acento, pelo Acordo Ortográfico.
  - `têm`, `vêm`, `mantêm`, `obtêm`, `contêm` (plural) × `tem`, `vem`, `mantém`, `obtém`, `contém` (singular).
  - `compito` (competir), `convirjo` (convergir), `remedeio` (remediar), `intermedeio` (intermediar).
- **Vocabulário raro para CAA:** `contrafazer`, `prepor`, `antepor`, `justapor`, `suster`, `ater`, `retrazer`, `bulir`, `advir` e `sobrevir` estão corretos, mas quase não aparecem na comunicação cotidiana. Fica a critério da equipe deixá-los fora das pranchas.

---

## Checklist de verificação

- [ ] `encobrir` → particípio `encoberto`
- [ ] `construir`, `cobrir` e `descobrir` aparecem uma vez só no relatório e no banco
- [ ] As conjugações de `construir`, `cobrir` e `descobrir` continuam idênticas às atuais
- [ ] Item 3.1 (`ir`): decisão do responsável registrada antes de qualquer mudança
- [ ] Item 3.2 (particípios duplos): verificado onde o particípio é usado; decisão registrada
- [ ] Nenhuma outra forma da lista foi alterada
- [ ] `VERBOS_REVISAO.md` gerado de novo por `app/tool/verbos_revisao.dart` e comparado com a versão anterior (o diff deve conter só as mudanças acima)
