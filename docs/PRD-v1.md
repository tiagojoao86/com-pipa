# PRD v1 — Aplicativo de Comunicação Alternativa e Aumentativa (CAA)

**Versão:** 1.1  
**Data:** 2026-06-10  
**Status:** Rascunho inicial

### Histórico de versões

| Versão | Data | Alterações |
|---|---|---|
| 1.0 | 2026-06-09 | Versão inicial |
| 1.1 | 2026-06-10 | Revisão da estratégia de imagens: banco próprio gerado por IA, bundled no app. Remoção de ARASAAC e Unsplash/Pexels do core. Adição do pipeline de geração como artefato de desenvolvimento. |

---

## 1. Visão do Produto

Criar um aplicativo mobile de Comunicação Alternativa e Aumentativa (CAA) focado em tablets Android, com portabilidade futura para iOS, que permita às pessoas com dificuldades de comunicação expressarem-se por meio de pranchas digitais interativas.

O diferencial central do produto é a **integração com inteligência artificial generativa**, eliminando a barreira de tempo e conhecimento técnico que hoje impede ou atrasa a criação e personalização de pranchas por parte de terapeutas e cuidadores.

---

## 2. Contexto e Problema

Aplicativos de CAA já existem no mercado (Grid 3, Snap Core First, TD Snap, Tobii Dynavox, etc.). O fluxo atual de trabalho de um terapeuta para criar ou personalizar uma prancha pode levar **horas** — buscando imagens, organizando layouts, configurando botões e testando com o usuário.

Os problemas centrais que este produto resolve:

1. **Criação manual demorada** — montar uma prancha do zero é trabalhoso e técnico
2. **Edição difícil** — adaptar pranchas existentes para um usuário específico é igualmente custoso
3. **Dependência de internet para recursos** — muitas soluções não funcionam bem offline
4. **Custo elevado** — a maioria dos softwares de CAA profissionais são pagos e caros

---

## 3. Público-alvo

### Usuário Final (pessoa com CAA)
- Crianças e adultos com dificuldades de comunicação verbal
- Condições típicas: TEA, paralisia cerebral, atraso intelectual, doenças degenerativas, afasia
- Uso em dispositivo pessoal (tablet), geralmente sob supervisão ou acompanhamento

### Usuário Configurador (terapeuta / cuidador / familiar)
- Fonoaudiólogos, terapeutas ocupacionais, pedagogos, cuidadores e familiares
- Responsáveis por criar, editar e compartilhar pranchas
- Precisam de uma ferramenta rápida, intuitiva e poderosa

---

## 4. Requisitos Funcionais Macro

### 4.1 Módulo de Uso (Player)

- Exibir a prancha ativa em modo fullscreen
- Navegar entre páginas ao tocar em botões de navegação
- Vocalizar o texto do botão ao ser tocado (TTS offline)
- Suportar grids de tamanho configurável: 2×2, 4×4, 8×8, 16×16 (e tamanhos intermediários)
- Botões podem conter: imagem + texto, só imagem, só texto
- Suportar ações de botão:
  - Falar o texto configurado
  - Navegar para outra página da prancha
  - Ambos (falar e navegar)
- Modo de uso bloqueado: impede acesso à edição sem PIN/biometria

### 4.2 Módulo de Edição de Pranchas

- Criar / editar / duplicar / excluir pranchas
- Criar / editar / duplicar / excluir páginas dentro de uma prancha
- Configurar layout grid de cada página (linhas × colunas)
- Criar / editar / excluir / mover botões dentro do grid
- Para cada botão, configurar:
  - Imagem (do banco bundled, ou gerada por IA sob demanda, ou importada pelo usuário)
  - Texto exibido
  - Texto falado (pode ser diferente do exibido)
  - Ação: falar, navegar para página, ambos
  - Cor de fundo
  - Tamanho relativo (botão pode ocupar múltiplas células)
- Pré-visualizar a prancha em modo de uso sem sair do editor
- Modo bloqueado: acesso ao editor protegido por PIN ou biometria

### 4.3 Banco de Imagens e Gestão

O app possui um **banco de pictogramas próprio**, gerado com IA e distribuído junto com o aplicativo. Não há dependência de serviços externos de terceiros para o fluxo principal de uso.

#### 4.3.1 Banco Bundled (offline, sempre disponível)
- Conjunto de pictogramas gerados por IA com estilo visual consistente e próprio
- Cobrindo o vocabulário núcleo de CAA em PT-BR (palavras mais frequentes, categorias essenciais)
- Atualizado e expandido a cada nova versão do app via pipeline de geração
- Pesquisável por palavra-chave, com suporte a sinônimos e categorias
- Indexado em SQLite local (Drift) para busca rápida
- Imagens em formato WebP otimizado, armazenadas nos assets do app

#### 4.3.2 Geração Sob Demanda (requer internet)
- Para palavras não encontradas no banco bundled, o usuário pode gerar uma imagem via IA
- Imagem gerada é salva localmente e sincronizada com a nuvem
- Passa a fazer parte do banco pessoal do usuário

#### 4.3.3 Fontes Complementares (importação pelo usuário)
- **Galeria do dispositivo**: importar imagem local
- **Câmera**: tirar foto diretamente no app
- Imagens importadas ficam salvas localmente e sincronizadas com a nuvem

### 4.4 Integração com Inteligência Artificial

#### 4.4.1 Geração de Imagens para Botões (sob demanda)
- Usuário digita a palavra ou descreve a imagem desejada em linguagem natural (PT-BR)
- App envia para API de geração de imagens com prompt template que garante estilo visual consistente com o banco bundled
- Imagem gerada pode ser aceita, regenerada ou descartada pelo usuário
- Imagem aceita é salva no banco local do usuário

#### 4.4.2 Geração de Pranchas / Páginas por IA
- Usuário descreve em linguagem natural o que quer (ex: "rotina matinal para criança de 8 anos com TEA")
- Opcionalmente, fornece uma estrutura JSON com os campos desejados
- IA retorna estrutura JSON completa da prancha/página com:
  - Nome, layout (grid), páginas, botões com texto e descrição de imagem sugerida
- App busca cada imagem no banco bundled; palavras não encontradas são geradas automaticamente via IA
- Usuário pode revisar e editar antes de salvar

### 4.5 Conta de Usuário e Sincronização

- Cadastro na primeira abertura do app (obrigatório para uso completo)
- Login por e-mail + senha
- Uma conta por usuário / dispositivo pessoal
- Sincronização automática com a nuvem:
  - Ao abrir o app (se online)
  - Ao fechar o app (se online)
  - Periodicamente em segundo plano (se online)
- Estratégia de conflito: last-write-wins por timestamp de modificação
- Sync cobre: pranchas, páginas, botões, e imagens geradas/importadas pelo usuário
- Imagens do banco bundled não são sincronizadas (já estão no app)
- Compartilhamento de pranchas entre contas:
  - Exportar prancha como link / código de compartilhamento
  - Importar prancha de outro usuário pelo link / código
  - Prancha importada fica como cópia independente na conta do receptor
- App funciona 100% offline; sincronização é transparente e não bloqueia o uso

### 4.6 Configurações e Perfil

- Configurar voz TTS (velocidade, pitch, idioma)
- Configurar PIN de bloqueio do modo de edição
- Gerenciar conta (alterar senha, fazer logout)
- Informações sobre uso de armazenamento local e na nuvem

---

## 5. Requisitos Não-Funcionais

| # | Requisito | Detalhe |
|---|---|---|
| RNF-01 | Offline-first | Todas as funcionalidades core funcionam sem internet. IA sob demanda e sync são features adicionais. |
| RNF-02 | Performance | Transição entre páginas < 200ms. Vocalização inicia < 500ms após toque. Busca no banco de imagens < 300ms. |
| RNF-03 | Acessibilidade | Botões com área mínima de toque adequada para usuários com dificuldades motoras. Suporte a switch access (Android). |
| RNF-04 | Confiabilidade | Nenhuma perda de dado por falha de sync. Conflitos resolvidos de forma previsível. |
| RNF-05 | Plataforma | Android 10+ (API 29+). Tablet-first (telas ≥ 9"). Portabilidade futura para iOS 16+. |
| RNF-06 | Segurança | Dados do usuário armazenados com criptografia. Senhas nunca armazenadas em texto puro. |
| RNF-07 | Privacidade | Nenhum dado sensível do usuário trafega para servidores de IA além do necessário para a geração. |
| RNF-08 | Distribuição | Inicialmente distribuição interna (APK direto). Estrutura compatível com publicação futura na Play Store e App Store. |
| RNF-09 | Tamanho do app | Apps de CAA profissionais são tipicamente grandes (ex: TD Snap ~3.5GB na App Store). O tamanho do bundle não é uma restrição — qualidade e completude do banco de imagens têm prioridade. |

---

## 6. Stack Tecnológica

### 6.1 Framework Mobile: Flutter (Dart)

**Escolha:** Flutter  
**Justificativa:**
- Renderização própria via Skia/Impeller — alta performance para grids complexos e animações de botões
- Cross-platform real: mesmo codebase para Android e iOS sem bridging
- Excelente suporte a layouts de tablet e responsividade
- Ecossistema maduro para todos os requisitos do projeto

### 6.2 TTS Offline: `flutter_tts`

- Wraps o motor TTS nativo do Android (Google TTS / eSpeak)
- Funciona 100% offline
- Suporta PT-BR nativamente
- Configurável: velocidade, tom, idioma

### 6.3 Storage Local: Drift (SQLite)

- ORM reativo para Flutter sobre SQLite
- Tipado, com migrations automáticas
- Armazena: pranchas, páginas, botões, metadados do banco de imagens, imagens do usuário, configurações
- Imagens do usuário armazenadas como arquivos no diretório do app (`path_provider`)
- Imagens do banco bundled armazenadas nos assets do app

### 6.4 Backend e Sincronização: Supabase

- **Auth**: email/senha (extensível para OAuth social)
- **Database**: PostgreSQL — armazena pranchas/páginas/botões e metadados de imagens do usuário em nuvem
- **Storage**: armazenamento de imagens geradas/importadas pelo usuário na nuvem (S3-compatible)
- **SDK Flutter** oficial e bem mantido
- Open source — pode ser self-hosted no futuro
- Sync implementado como camada customizada: Drift (local) ↔ Supabase (cloud), por timestamp

### 6.5 Banco de Imagens Bundled

O banco de pictogramas é um **ativo de produto**, não uma dependência de serviço externo.

**Estratégia:**
- Lista de palavras curada manualmente (vocabulário núcleo CAA em PT-BR, informado por literatura especializada e referências do segmento como ARASAAC — usado apenas como inspiração para curadoria, sem integração técnica)
- Para cada palavra, imagem gerada via Stability AI com prompt template de estilo fixo
- Resultado: banco de pictogramas com identidade visual própria e consistente
- Imagens em WebP otimizado (256×256px), indexadas por palavra-chave, categoria e sinônimos

**Pipeline de geração (artefato de desenvolvimento):**
```
word-bank.json
     │
     ▼
scripts/generate-bank.py   ← chama Stability AI em batch
     │
     ▼
assets/image-bank/         ← imagens geradas
     │
     ▼
assets/image-bank-index.db ← índice SQLite (palavras, categorias, sinônimos)
     │
     ▼
flutter build              ← bundled no APK/IPA
```

O pipeline é executado antes de cada release para atualizar e expandir o banco.

### 6.6 IA — Geração de Pranchas: Claude API (Anthropic)

- Modelo: `claude-sonnet-4-6` (custo/benefício) ou `claude-opus-4-8` para geração mais complexa
- Entrada: linguagem natural ou JSON parcial
- Saída: JSON estruturado com definição completa da prancha
- PT-BR nativo

### 6.7 IA — Geração de Imagens Sob Demanda: Stability AI (SDXL)

- API cloud para geração de imagens estilizadas
- Prompt template com estilo fixo garante consistência com o banco bundled
- Alternativa avaliável: `fal.ai` (menor latência, custo competitivo)
- Também utilizado no pipeline de geração do banco bundled (ver 6.5)

### 6.8 State Management e Arquitetura

- **Riverpod**: gerenciamento de estado reativo, padrão atual do ecossistema Flutter
- **Clean Architecture**: separação em camadas (presentation / domain / data)
- **Repository Pattern**: abstração do acesso a dados (local vs. remoto)

---

## 7. Arquitetura de Alto Nível

```
┌──────────────────────────────────────────────────────┐
│                  Flutter App (Dart)                  │
│                                                      │
│  ┌─────────────────┐    ┌──────────────────────────┐ │
│  │  Módulo Player  │    │    Módulo Editor         │ │
│  │  (uso da CAA)   │    │  (criação/edição)        │ │
│  └────────┬────────┘    └────────────┬─────────────┘ │
│           │                          │               │
│  ┌────────▼──────────────────────────▼─────────────┐ │
│  │              Camada de Domínio                  │ │
│  │     (pranchas, páginas, botões, imagens)        │ │
│  └────────────────────────┬────────────────────────┘ │
│                           │                          │
│  ┌────────────────────────▼────────────────────────┐ │
│  │              Camada de Dados                    │ │
│  │  ┌──────────────┐    ┌──────────────────────┐   │ │
│  │  │ Drift/SQLite │    │  Supabase SDK        │   │ │
│  │  │ (local)      │◄──►│  (cloud sync)        │   │ │
│  │  └──────────────┘    └──────────────────────┘   │ │
│  │  ┌──────────────┐    ┌──────────────────────┐   │ │
│  │  │ Banco bundled│    │  path_provider       │   │ │
│  │  │ (assets app) │    │  (imagens usuário)   │   │ │
│  │  └──────────────┘    └──────────────────────┘   │ │
│  └─────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────┘
                           │
        ┌──────────────────┼───────────────────┐
        │                  │                   │
┌───────▼──────┐  ┌────────▼───────┐  ┌───────▼──────────────┐
│  Supabase    │  │  Claude API    │  │ Stability AI (SDXL)  │
│  (auth +     │  │  (geração de  │  │ · geração sob demanda │
│   storage)   │  │   pranchas)   │  │ · pipeline do banco   │
└──────────────┘  └───────────────┘  └──────────────────────┘

─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─

Pipeline de geração (artefato de dev, fora do app):

  word-bank.json ──► generate-bank.py ──► Stability AI
                                               │
                               assets/image-bank/ + index.db
                                               │
                                        flutter build
```

---

## 8. Resumo da Stack

| Camada | Tecnologia |
|---|---|
| Framework mobile | Flutter (Dart) |
| TTS offline | `flutter_tts` (motor nativo Android/iOS) |
| Storage local | Drift (SQLite) + `path_provider` |
| Backend / Sync | Supabase (Auth + Postgres + Storage) |
| State management | Riverpod |
| Banco de pictogramas | Próprio, gerado por IA, bundled no app |
| IA — geração de pranchas | Claude API (Anthropic) |
| IA — geração de imagens | Stability AI (SDXL) |
| Pipeline de geração | Script Python (artefato de dev, fora do app) |
| Arquitetura | Clean Architecture + Repository Pattern |

---

## 9. Próximos Passos

1. **Levantamento de Requisitos Funcionais Detalhados** — especificar cada módulo com casos de uso, fluxos de tela e regras de negócio
2. **Levantamento de Requisitos Não-Funcionais Detalhados** — performance, segurança, acessibilidade
3. **Curadoria da lista de palavras** — definir vocabulário núcleo CAA em PT-BR para o banco bundled inicial, com apoio de literatura especializada e fonoaudiólogos
4. **Definição do estilo visual** — criar e validar o prompt template de geração para garantir identidade visual consistente
5. **Modelagem do banco de dados** — esquema local (Drift) e cloud (Supabase/Postgres)
6. **Prototipagem de UI** — wireframes das telas principais
7. **Planejamento de sprints** — divisão do desenvolvimento em etapas incrementais
8. **Setup do ambiente** — repositório, CI/CD, ambientes (dev/staging/prod)

---

*Última atualização: 2026-06-10*
