1. Geral:

Desenvolver um app de Comunicação Alternativa Aumentativa com 3 módulos macro: app para uso e configuração, e um backend para registrar usuários e guardar os arquivos por estes criados. As especificações de tecnologia deve seguir aquelas especificadas no item 6 do arquivo PRD-v1.md.

O APP será um SPA.

Glossário:
Prancha: conjunto de páginas que o usuário manipula no app e salva no backend, ele possui as suas próprias configurações.

Página: local onde o usuário irá colocar seus botões vocalizadores

Botão: pictograma associado a uma palavra que irá gerar ações, como vocalizar uma palavra, navegar para outra pagina, etc.

Layout: quantidade de linhas e colunas que compões uma pagina, sendo que o cruzamento de uma linha com uma coluna é onde será colocado o botão. De uma forma geral o layout define quantos botões cabem em uma página.

2. Tela

Os elementos principais do sistema são:
* Barra superior, contendo data/hora no centro, e um botão a direita para acessar as configurações.
* Tela principal abaixo da barra de status.

A tela principal pode ter os seguintes elementos:
- Barra de atividades: barra que contém um botão para vocalização em sequencia de palavras escolhidas pelo usuário, um espaço onde vão aparecer os pictogramas (com as respectivas palavras) escolhidas pelo usuário e um botão para limpar essa lista de pictogramas selecionados. A barra de atividades pode ser ocultada nas configurações da prancha.

- Paginas: sessão que fica abaixo da barra de atividades e que mostra a pagina atual do usuário, quando o usuário navega para outra pagina, essa parte é alterada mostrando a nova pagina solicitada. A pagina recebe configurações da prancha, por exemplo, uma quantidade de botões (5 linhas e 4 colunas), mas que possue configurações próprias como "Titulo", "cor de fundo" e algumas configurações que sobrepõe a configuração padrão da prancha, por exemplo, uma quantidade de botões específica (4 linhas e 4 colunas). Cada pagina criada pelo usuário terá um layout, por exemplo (5 linhas e 7 colunas), caso o usuário queria ultrapassar o tamanho do layout, isso deve ser permitido, é como se a pagina fosse composta de várias paginas que podem ser trocadas rolando para cima ou para baixo. Os slots para os botões não utilizados devem: ficarem ocultos no modo uso. E quando no modo configuração mostra a disponibilidade para criar um botão naquele lugar/slot.

* Barra lateral: a barra lateral ocupa o espaço de 1 coluna de botões, e é totalmente customizável pelo usuário, a diferença é que a barra lateral é é alterada durante a navegação permanecendo a mesma durante todo o uso do sistema. A barra lateral também pode ser ocultada nas configurações da prancha.

* Configurações: as configurações são acessadas pelo botão de configurações, e abre no formato "drawer" de baixo para cima. As sessões principais as configurações são:
- Prancha: configurações da prancha ativa no momento
- Página: configurações da pagina atual
- Botão: configuração do botão selecionado
- Sincronização: status de sincronização da prancha com o servidor, com a possibilidade de executar um sincronização com o servidor, ou baixar do servidor uma prancha pré existente
- Usuário: usuário que está logado na prancha, podendo fazer logoff, e login com outro usuário.

3. Fluxos desejados (caminhos felizes)

3.1 Entrada no sistema (primeira vez - com criação de conta): usuário abre o app, cria conta, insere um apelidos para o vinculo do app com a conta, sistema abre com a prancha modelo aberta.

3.2 Entrada no sistema (primeira vez - sem criação de conta): usuário abre o app, faz login, insere um apelido par ao vinculo do app com a conta, sistema abre com a prancha modelo aberto.

3.3 Entrada no sistema (segunda vez em diante): usúario abre o app e o sistema abre com a ultima prancha aberta

3.4 Criar uma nova prancha: usuario já com o app aberto, clica em configurações > prancha > criar nova prancha. Escolhe o layout padrão da prancha. O sistema cria uma prancha nova, com uma pagina no layout escolhido mas sem nenhum botão configurado, com a barra superior e a barra lateral visíveis.

3.5 Criar/Editar um botão. O usuário clica no botão "Configurações", seleciona um slot disponível ou ocupado, e pode: 
- alterar o pictograma (selecionando outro do banco de imagem)
- alterar o texto associado
- criar uma exceção sonora para quando o vocalizador não atender corretamente a leitura - nessa situação o usuário pode escrever a palavra como "se lê" a fim de alterar o comportamento padrão do vocalizador.
- alterar a cor de fundo do botão 
- alterar as ações do botão. Vamos iniciar com 2 ações somente que podem acontecer juntas ou não. Ação de "vocalizar"", e Ação de "ir para outra pagina". um botão pode somente vocalizar, ou somente ir para outra pagina, ou vocalizar e ir para outra pagina.
- excluir o botão (ele volta a ser oculto para o utilizador)

3.6 Criar editar em lote. O usuário usa a função de selecionar vários, e tudo que ele editar para 1 será aplicado para todos os botões selecionados

3.7 Visualizar paginas existentes: O usuário acessa as configurações e nas configurações da prancha pode visualizar todas as paginas criadas dentro da prancha. Nesse menu também é possível remover alguma pagina existente ou criar uma nova pagina em branco.

3.8 Criar uma nova pagina: duas formas inciais para criar uma nova pagina. Nas configurações da prancha, onde visualiza as paginas existentes. Ou quando o usuário escolher a ação "ir para outra pagina" no botão, essa outra pagina pode ser uma nova pagina. Ao criar uma pagina o usuário escolhe um Titulo (nome), um pictograma que representa essa pagina, e se a pagina vai ter um layout diferente da configuração da prancha. Ao criar uma nova pagina o usuário pode selecionar um template (outra pagina), e o sistema deve gerar uma copia da pagina modelo, alterando o titulo para o novo titulo informado ou então adotado o padrão (Cópia de pagina 'x')


---------- Não implementar essa parte ainda -----------------
3.x Criar uma nova pagina usando linguagem natural. O usuário vai criar uma nova pagina, apenas digitando o que deseja, e uma IA (LLM) irá gerar a pagina conforme as orientações do usuário. A IA tbm deve conseguir ler algum modelo que o usuário queria utilizar.
Exemplo 1: Crie uma pagina 4x4 com os seguintes botões: comer, andar, nadar, meditar, escutar, escrever, pular, correr, conversar, brincar..
A IA deve criar uma pagina com os pictogramas mais aproximados com botões apenas de vocalização. Se faltaram palavras para completar todo quadro 4x4 os outros slots devem parmanecerem vazios. 

Exemplo 2: Crie uma pagina para conjugar o verbo Pular conforme o modelo "verbo nadar".


