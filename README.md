# Escala de Músicos — versão 2.7.5

Aplicativo de escalas para celular e computador. **Músico não tem login
nem senha**: seleciona o nome uma vez (fica gravado no aparelho) e, nas
próximas aberturas, já vê as próprias escalas (data, culto, ministério,
instrumento e equipe completa), com opção de trocar de músico, ver
todas as escalas e adicionar direto ao Google Agenda. Músico só
visualiza: sem confirmar presença, sem pedir troca, sem copiar escala
e sem ver alertas — isso é só do admin. **Login e senha são só do admin** (no site público, e-mail e senha do
Supabase), que monta e aprova as escalas. **Não existe criar admin pelo
site**: conta de admin nasce só no painel do Supabase, criada pelo dono
do projeto. Não há cadastro de WhatsApp/e-mail de músico.

Já vem com os dados completos da planilha: os 26 músicos cadastrados
(categoria, instrumentos que tocam, ministérios e disponibilidade por
semana do mês — 1º a 5º sábado/domingo), as 44 escalas de out/2026 a
jan/2027 (Freedom, Louvor Domingo, Orquestra e Geral, incluindo Guitarra 2
e Voz 1–8) e padrões reutilizáveis de cada ministério. **Todos os
convidados** (Alison, Dimmy, Eliasafe, Jhony, Samuel (Glaucio), Zabdiel
e quem mais for cadastrado) levam só a **etiqueta amarela
"Convidado"** — nome, cartão, avatar e borda iguais aos dos músicos
locais — e aparecem separados deles.

O app confere as regras da planilha em cada escala (alertas só para o
admin, ao criar/revisar a agenda): músico duplicado em
dois instrumentos, fora do ministério, indisponível
naquela semana do mês e escala sem músicos — mostrando ✅ Regular quando
está tudo certo. Além disso, confere instrumento × músico e o horário
especial por dia da semana (ex.: Gabriel Fialho só após 18h no sábado;
domingo normal). Aviso que estiver certo para uma data pode ser ignorado
só naquela escala, com motivo e registro, sem apagar a regra.

## Novo na 2.7.5 — aviso do Helton + auditoria completa

- **O aviso "Conferir cadastro" agora recalcula dos dados atuais**
  (observação × disponibilidade). Era esse o bug: o aviso do Helton era
  fixo pelo nome, por isso continuava mesmo removendo a observação.
  Agora, apagar/alterar a observação **ou** corrigir a disponibilidade
  faz o aviso sumir sozinho — inclusive com os dados que já estão no
  banco. Se a divergência for intencional, o botão **Ignorar este
  aviso** registra a decisão (data e motivo) e dá para desfazer; se a
  observação/disponibilidade mudar e continuar divergindo, o aviso volta.
- **Auditoria completa do código:** código morto de confirmação/troca
  removido (inclusive as funções antigas no banco, via SQL novo), trava
  central das ações e formulários do admin, sessão local conferida no
  cadastro, sincronização em fila (baixar não atropela salvamento e o
  login renova sozinho quando o token vence), dado antigo ou data
  inválida não derruba o app, presença nas métricas por culto e dentro
  do período, CSV protegido contra fórmula, Google Agenda virando a
  meia-noite (vigília), aviso de ensaio × horário especial, modal com
  Esc e foco preso, importação de backup validada antes de substituir e
  ministério reconhecido também pelo id (renomear não quebra a automação).
- **Para atualizar:** rode o `supabase.sql` novo uma vez no SQL Editor
  (adiciona a coluna do aviso ignorado e remove as funções antigas; não
  apaga escalas), cole de novo a sua linha `SUPABASE_PUBLICO` preenchida
  no `index.html` novo e suba os 8 arquivos. Confira **versão 2.7.5**
  no rodapé. Sem rodar o SQL, o app continua salvando normalmente — só o
  registro de "aviso ignorado" passa a valer no banco depois do SQL.

## Novo na 2.7.4 — segurança do admin

- **Ninguém vira admin abrindo o link.** No site público sumiu a tela de
  criar admin/senha: visitante só visualiza as escalas aprovadas, sem
  login, e a Área do admin pede **e-mail e senha do Supabase**.
- **Conta de admin nasce só no Supabase** (Authentication → Users),
  criada pelo dono do projeto. O papel (`admin`/`super_admin`) é
  conferido no banco: escrita só de admin autenticado (RLS) e leitura
  pública só de escala aprovada. Usuário novo entra **sem** papel de
  admin; outro admin só ganha papel pela mão do **super admin**
  (Admin → Cadastro → Acessos).
- **Admin local só em modo local de verdade:** abrindo o arquivo no
  computador (ou localhost) e **sem banco conectado**. Ele não publica
  nada e nunca escreve no Supabase. Com o banco conectado, vale só o
  login do Supabase.
- **Para o músico ver atualizado sem conectar nada:** antes de subir no
  GitHub, cole a Project URL e a chave **publicável** (anon public) na
  linha `SUPABASE_PUBLICO` do `index.html` (ou use o botão **Copiar
  linha SUPABASE_PUBLICO** em Admin → Backup do banco). Essa chave é
  pública por design — ela só lê escala aprovada. A chave
  secreta/`service_role` nunca vai no site, e o app recusa.
- Rode o `supabase.sql` novo uma vez (só ajusta papéis/RLS, não apaga
  escalas) e confira **versão 2.7.4** no rodapé depois de subir.

## Novo na 2.7.3

- **Painel do admin lado a lado:** as 4 seções (**Métricas, Eventos,
  Cadastro e Backup do banco**) agora ficam como abas numa linha só no
  topo, e o conteúdo da aba escolhida aparece embaixo (uma por vez).
  No celular as 4 continuam lado a lado, com o ícone em cima do nome.
  Mesma ordem e mesmo conteúdo; as subseções de Eventos e Cadastro
  seguem minimizadas, uma embaixo da outra. O painel abre em Métricas.

## Novo na 2.7.2

- **Primeiro acesso/login do admin alinhado:** cartão centrado, colunas
  iguais e rótulos numa linha só (nome × e-mail e criar × confirmar
  senha lado a lado, sem campo torto).
- **Nomes de culto com recorrência completa** (Cadastro → Nomes de
  culto → **Quando acontece**): qualquer data; todo sábado/domingo;
  1º, 2º, 3º, 4º, 5º e último domingo do mês; 1º–5º e último sábado
  do mês; último dia do ano (Virada, 31/12); primeiro dia do ano
  (01/01); data fixa todo ano (dia/mês); e dia da semana específico.
- **Sugestão pela regra mais específica:** ao criar a escala (manual ou
  automática), o nome vem pela data — 31/12 é Virada, 1º domingo é
  Ceia, 2º domingo é o que estiver cadastrado para ele, e assim por
  diante. Padrões: Jovens todo sábado, Domingo todo domingo, Ceia no
  1º domingo e Virada no último dia do ano (cadastro antigo da Virada
  em "qualquer data" é ajustado sozinho).

## Novo na 2.7.1

- **Sem textos explicativos nas telas:** saíram observações, rodapés
  explicativos e blocos "como funciona" do app inteiro. Ficaram só
  rótulos curtos e alertas necessários.
- **Ajuda só em balão:** pare o mouse sobre um ícone/botão (no celular,
  toque longo) e aparece a explicação curta. Onde precisa, há um
  ícone **?** discreto com o mesmo balão.

## Novo na 2.7.0

- **Painel do admin reorganizado, sem duplicação:** 4 seções
  minimizadas, uma embaixo da outra (clica e abre, só uma por vez):
  **1) Métricas, 2) Eventos, 3) Cadastro, 4) Backup do banco**.
- **Em Eventos:** **Gerar escalas automaticamente** (absorve a antiga
  Automação), **Nova escala** e **Escalas** — subseções minimizadas,
  sem botões duplicados nem textão.
- **Nova escala de qualquer tipo/dia:** escolha data, nome do culto e
  ministérios (um ou vários; vários viram um card só). Sugestão pela
  data: sábado Freedom, domingo Louvor + Orquestra, outro dia Geral.
- **Cadastro de nomes de culto** (Cadastro → Nomes de culto): sábado
  Culto de Jovens, domingo Culto de Domingo, 1º domingo Culto de
  Ceia, e Batismo/Virada/Vigília/Congresso/Consagração em qualquer
  data. Editável; ao criar a escala o nome vem sugerido pela data,
  dá para trocar pela lista ou digitar um novo (entra no cadastro).
  A geração automática usa esses nomes.
- **Modelos de mensagem WhatsApp** (Cadastro → Modelos de mensagem
  WhatsApp): domingo (Louvor + Orquestra), sábado e genérico, no
  formato do grupo, editáveis com variáveis ({data}, {culto},
  {equipe}, {louvor}, {orquestra}, {bateria}, {baixo}, {violao},
  {guitarra}, {teclado}, {link}…), pré-visualização, copiar e
  restaurar padrão. Nomes saem **sem @** e o link da agenda é
  configurável (cole o link do app publicado).
- **Em Cadastro** ficam também Músicos, Instrumentos, Ministérios,
  Padrões e Acessos (admins).
- Nomes de culto e modelos de WhatsApp ficam salvos **neste aparelho**
  (e no backup .json): ainda não têm tabela no Supabase, então não
  sincronizam entre aparelhos.

## Novo na 2.6.7

- **Ações do admin em barra de ícones clean:** uma barra por card/dia,
  sempre na mesma ordem — copiar escala, WhatsApp, agenda, adicionar
  ministério (+), editar, presença (escalas passadas), músico cancelou
  e excluir por último, separado. Cada ícone tem tooltip/rótulo.
  Saíram os botões escritos embaixo do card e o duplicar (o ícone de
  copiar agora copia a escala).
- **Músico cancelou é no dia, não por ministério:** um ícone por card;
  escolhe músico/instrumento e substituto uma vez e vale para todos os
  ministérios daquele culto (ex.: Louvor + Orquestra), com registro no
  histórico de cada linha. Presença/falta também é um registro por
  músico no dia. A visão do músico continua só com o botão escrito
  **Adicionar ao Google Agenda**.

## Novo na 2.6.6

- **Sem botão de convite da agenda do admin:** removido de todas as
  telas (inclusive o equivalente "Agenda" na lista de Eventos do
  admin). Ficam **Copiar escala**, **Mensagem WhatsApp** e
  **Adicionar ao Google Agenda** (este último agora também na lista de
  Eventos e nas aprovadas da Automação).

## Novo na 2.6.5

- **Admin da escala mais nova para a mais antiga:** a lista de Eventos
  do admin mostra primeiro as escalas mais novas (a visão do músico
  continua próxima escala primeiro).

## Novo na 2.6.4

- **Automação mais limpa:** saiu o bloco "Como funciona"; os horários
  padrão ficam logo abaixo de "Começar em", uma linha por dia na ordem
  ensaio início · ensaio fim · culto início · culto fim (sábado e
  domingo). Fim do ensaio editável; sem definir, o ensaio vai das
  17:30 até o início do culto.

## Novo na 2.6.3

- **Um card por data/culto:** escalas da mesma data e do mesmo culto
  (ex.: Culto da Virada com Orquestra + Geral, como o domingo Louvor +
  Orquestra) aparecem num card só, com uma seção por ministério, em
  Minhas escalas, Todas, rascunhos, pré-visualização e na lista do
  admin; um botão Google Agenda por card. Ao criar na mesma data, o
  editor oferece juntar no mesmo card.

## Novo na 2.6.2

- **Lista de músicos clean:** na escolha do nome, só o nome (sem
  descrição de escalas/instrumentos/ministérios), mantendo as seções
  Músicos locais × Convidados e só a etiqueta "Convidado" em amarelo.
- **Sem opção Ícones:** músicos sempre em lista, em todo o app — um
  filtro/controle a menos.
- **Disponibilidade igual aos outros filtros:** chips
  **Todos / Sábado / Domingo / Sábado e domingo**.
- **Perfil sem bloco "Contato":** saiu a informação de que o app não
  cadastra WhatsApp/e-mail de músico da tela do músico.

## Novo na 2.6.1

- **Só a etiqueta "Convidado" em amarelo.** Nome, linha/célula da
  escala, cartão, avatar, borda, barra das métricas e imagem exportada
  do convidado voltaram ao padrão normal, igual aos músicos locais, em
  todas as telas (escala, seleção, listas, admin e métricas) — menos
  poluição visual.

## Novo na 2.6.0

- **Todos os convidados identificados** em todas as telas — não só
  Alison/Eliasafe (desde a 2.6.1, só a etiqueta "Convidado" é amarela).
  A distinção interna de quem é do rodízio regular continua só para a
  automação, sem rótulo diferente na tela.
- **Músicos locais e Convidados separados** em duas seções, na escolha
  do nome e em Admin → Cadastro → Músicos, com contagem de cada grupo.
- ~~**Lista ou Ícones**~~ (removido na 2.6.2: agora é só lista).
- **Equipe da escala em lista:** uma linha por instrumento —
  ícone + "Bateria — Adonias" — no detalhe, em Minhas escalas, em
  Todas, nos rascunhos e na pré-visualização. Domingo continua com
  Louvor e Orquestra em seções separadas.
- **Filtros múltiplos em chips:** em Todas as escalas dá para marcar
  vários ministérios ao mesmo tempo (ex.: Louvor Domingo + Orquestra),
  ligando/desligando nos chips, combinando com a busca e com Mostrar
  passadas; "Todos" limpa a seleção. O mesmo padrão vale para
  instrumento/ministério/tipo nos filtros de músicos e nas métricas.
- **Primeiro acesso do admin simples:** usuário fixo `admin` e você cria
  a senha na hora (criar + confirmar) — sem senha gerada para copiar.
  Esse admin vira o super admin e cadastra os outros depois. Se já
  existia senha antiga gerada/perdida neste aparelho, a tela de acesso
  oferece redefinir o super admin sem apagar escalas nem músicos.
  *(Desde a 2.7.4, isso só vale no modo local, sem banco. No site
  público não há criar admin: é e-mail e senha do Supabase.)*

## Novo na 2.5.0

- **Músico só visualiza:** saíram Confirmar presença / Não posso / Pedir
  troca e Copiar escala da tela do músico. Copiar escala e mensagem de
  WhatsApp ficam só no admin (Admin → Eventos).
- **Alertas só do admin:** a observação em vermelho (ex.: Eliasafe fora
  do domingo dele) aparece só ao criar/revisar a agenda no admin.
- **Ícones desenhados** dos instrumentos: bateria, baixo, violão,
  guitarra, teclado e microfone (vozes).
- **Google Agenda direto:** o botão do músico abre o Google Agenda com
  o evento preenchido (ensaio, culto, ministério, instrumento e equipe).
- **Domingo em duas linhas:** Louvor Domingo + Orquestra no mesmo culto,
  juntos ao criar/editar e ao visualizar, com base compartilhada
  (violão só no Louvor).
- **Geral = evento especial:** ignora todas as regras; qualquer músico
  pode tocar, sem alertas.
- **Horários padrão:** sábado culto 19:30–21:00, domingo 18:30–20:30,
  ensaio 17:30 nos dois — ensaio editável pelo admin/ministro em cada
  evento. Automação já gera com esses horários.

## Novo na 2.3.0

- **Músico sem login, só visualização** (decisão do Tiago). A opção de
  login de músico no Supabase continua documentada em Admin → Cadastro → Acessos (admins)
  para o futuro, mas não é o padrão.
- **Métricas (Admin → Métricas):** quem toca mais e quem
  toca menos por período (este mês, este ano, últimos 90 dias ou tudo),
  com filtro por instrumento e ministério, gráfico de barras, última vez
  que tocou, próxima escala, % de presença e confirmações. Louvor +
  Orquestra no mesmo domingo contam 1 culto.
- **Cancelamento com substituto:** numa escala aprovada, “Músico
  cancelou” registra quem cancelou, motivo e data, sugere substitutos
  compatíveis (e aplica na outra escala do mesmo culto, se for o caso).
  O substituto entra na escala e o histórico completo + ranking de quem
  cancela mais ficam em Métricas. Dá para desfazer.
- **Sem contato de músico** cadastrado em lugar nenhum.
- **Filtros de músicos** por instrumento, ministério, tipo (músicos
  locais / convidados) e disponibilidade, na escolha do nome
  e no admin (múltiplos em chips desde a 2.6.0).
- ~~Confirmação de presença com código~~ (removida na 2.5.0: músico só
  visualiza; o histórico antigo continua no admin).
- **Exportar o mês:** imagem PNG pronta para o grupo ou texto para
  colar, em Admin → Eventos → Escalas.
- **Aniversário opcional** (só dia/mês, sem ano) com lista de
  aniversariantes em Métricas. **Tema claro/escuro/automático** no botão ◐.
- **Segurança reforçada:**
  leitura pública só de escala aprovada; rascunho, cancelamentos,
  confirmações, trocas, presença e padrões só do admin no banco; escrita
  só do admin; app recusa a chave `service_role`; textos escapados e CSP.

### Ideias avaliadas

Implementadas: repertório/tom,
chegada/passagem de som, indisponibilidade pontual, troca com aprovação,
lembrete no app + alarme no calendário, relatório mensal (imagem, texto
e CSV), backup/exportação, falta/atraso, vozes/backing e observação do
evento visível ao músico.
Ficaram como sugestão (precisam de serviço externo ou poluiriam a tela):
lembrete automático por push/WhatsApp disparado sozinho e login de
músico (estrutura pronta no banco, desligada de propósito).

## Primeiro admin (passo a passo) — só no Supabase

Não existe cadastro de admin no site. O primeiro admin é criado por
você, dono do projeto, no painel do Supabase — uma única vez:

1. Entre em **supabase.com** e abra seu projeto.
2. **SQL Editor → New query**: cole o `supabase.sql` deste pacote e
   clique em **Run** (se já tinha rodado, rode o novo por cima: não
   apaga escalas).
3. **Authentication → Users → Add user**: crie **o seu usuário** com
   seu e-mail e uma senha forte (se aparecer a opção de confirmar o
   e-mail automaticamente, marque).
4. **SQL Editor → New query**: rode a linha abaixo trocando
   `SEU-EMAIL` pelo seu e-mail. É ela que te marca como
   **super admin** no banco:

   ```sql
   insert into public.profiles (id,email,role) select id,email,'super_admin' from auth.users where email='SEU-EMAIL' on conflict (id) do update set role='super_admin', email=excluded.email;
   ```

5. **Authentication → Providers → Email**: desligue
   **“Allow new users to sign up”**, para ninguém criar conta sozinho.
   (Mesmo se ficasse ligado, conta nova entra sem papel de admin e não
   edita nada — mas desligado é o certo.)
6. **Settings → API**: copie a **Project URL** e a chave
   **publicável** (anon public). Cole as duas na linha
   `SUPABASE_PUBLICO` do `index.html` antes de subir no GitHub — assim
   todo músico já abre o link vendo as escalas atualizadas, sem
   conectar nada e sem login. Nunca cole a chave
   secreta/`service_role`.
7. Abra o site, toque em **Admin** e entre com **seu e-mail e senha do
   Supabase**. Se o banco estiver vazio, **Admin → Backup do banco →
   Enviar dados deste aparelho para o banco**.

**Outro admin depois:** você cria a conta dele em
**Authentication → Users → Add user** e, logado como super admin no
app, marca o papel dele em **Admin → Cadastro → Acessos (admins)**
(Atualizar usuários do Supabase → papel Admin → Salvar papel). Admin
comum não altera papéis, e ninguém se promove sozinho.

### Esqueceu a senha do admin (Supabase)

A recuperação é pelo painel do Supabase: **supabase.com → seu projeto →
Authentication → Users**, clique no seu usuário e use a opção de
redefinir/enviar recuperação de senha. Se você entra mas o app diz que
o login não é de admin, rode de novo a linha do passo 4 com seu
e-mail.

### Modo local (sem banco) — só no seu computador

Abrindo o `index.html` como arquivo no computador (ou localhost) e sem
banco conectado, existe um admin local deste aparelho: usuário fixo
`admin`, você cria a senha na primeira vez e pode redefinir em
**Admin → Redefinir super admin neste aparelho** (não apaga escalas nem
músicos). Esse admin **não publica nada**: assim que o banco é
conectado, ele deixa de valer e o painel só abre com e-mail e senha do
Supabase. No site público (GitHub Pages) não há admin local.

## Gerar escalas automaticamente (com aprovação)

Em **Admin → Eventos → Gerar escalas automaticamente**, o app gera as escalas do período escolhido
seguindo os padrões reais: **sábado Freedom (Culto de Jovens)**;
**domingo Louvor + Orquestra no mesmo culto**, com a mesma base e violão
só no Louvor; **1º domingo do mês é Culto de Ceia**. Eventos
especiais/Geral continuam manuais e a automação pula essas datas, assim
como qualquer data que já tenha escala.

A escolha respeita instrumento, ministério, disponibilidade da semana do
mês e horário especial, com rodízio justo pelo histórico. Tudo nasce como
**rascunho aguardando aprovação**: o músico não vê e o envio por
WhatsApp fica bloqueado até o admin aprovar. Só depois de aprovar
a escala fica visível e o envio é liberado, com registro.

## Publicar no GitHub Pages (uma vez)

1. Crie um repositório novo no GitHub (ex.: `escala-de-musicos`).
2. Envie os 8 arquivos deste pacote **soltos na raiz** do repositório:
   `index.html`, `manifest.webmanifest`, `sw.js`, `icon-192.png`,
   `icon-512.png`, `apple-touch-icon.png`, `README.md`, `supabase.sql`.
3. Em **Settings → Pages**, escolha **Deploy from a branch**, branch
   `main`, pasta `/ (root)`.
4. Antes de enviar, confira a linha `SUPABASE_PUBLICO` do `index.html`
   preenchida com Project URL + chave publicável (passo 6 do primeiro
   admin). Sem isso, cada visitante vê só a cópia deste aparelho.
5. Confira no rodapé do app: **versão 2.7.4**.

Repositório e site públicos são visíveis para qualquer pessoa com o link:
nomes e escalas aprovadas são a visualização do músico. Rascunhos e histórico não vão para o site — ficam no banco, só do admin.
Não publique o backup .json.

## Banco de dados próprio (Supabase, grátis) — recomendado

Sem o banco, o app funciona em **modo local**: cada aparelho guarda a sua
cópia. Com o banco conectado, o músico visualiza as escalas aprovadas
**sem login** (só visualização), e só o admin (login/senha) edita,
aprova, copia a escala, vê alertas, cancelamentos e o histórico.

1. Crie a conta gratuita em **supabase.com** e um projeto novo.
2. **SQL Editor → New query**: cole `supabase.sql` e clique em **Run**.
   Se o banco já existia, rode o novo de novo: só adiciona/ajusta o que
   falta (papéis de admin, RLS de escrita só do admin autenticado,
   leitura pública só de escala aprovada; não apaga escalas).
3. Crie **o seu usuário super admin** seguindo o passo a passo
   **Primeiro admin** acima (Authentication → Users → Add user + linha
   que marca `super_admin` + desligar “Allow new users to sign up”).
   Outros admins: você cria a conta no Supabase e marca o papel no app
   (Admin → Cadastro → Acessos), logado como super admin.
4. **Settings → API**: copie **Project URL** e a chave **publicável**
   (anon public — nunca a secreta/`service_role`; o app recusa) e cole
   na linha `SUPABASE_PUBLICO` do `index.html` antes de publicar.
5. No site, toque em **Admin**, entre com e-mail e senha do Supabase e,
   se o banco estiver vazio, clique em **Enviar dados deste aparelho
   para o banco** (Admin → Backup do banco). Daí em diante, tudo que o
   admin salvar publica para todos; o músico só visualiza, sem login.

## Instalar como app

- **Android (Chrome):** menu ⋮ → “Instalar app” (ou o botão no app).
- **iPhone/iPad (Safari):** Compartilhar → “Adicionar à Tela de Início”.
- **Computador (Chrome/Edge):** ícone de instalar na barra de endereço.

Depois da primeira visita, abre mesmo sem internet, mostrando a última
escala baixada.

## Atualizar

Suba os 8 arquivos novos por cima dos antigos no GitHub (com a linha
`SUPABASE_PUBLICO` do `index.html` preenchida). Cache versionado
(`escala-v2.7.5`): os aparelhos pegam a versão nova sozinhos e o rodapé
mostra **versão 2.7.5**. Na 2.7.5, rode o `supabase.sql` novo uma vez
no SQL Editor (coluna do aviso ignorado + remoção das funções antigas,
sem apagar escalas). Nomes de culto e modelos de WhatsApp ficam no
aparelho/backup, sem tabela nova.

## Backup

Admin → Backup do banco exporta/importa `.json` com tudo (inclui o
histórico do admin — guarde como documento pessoal).
