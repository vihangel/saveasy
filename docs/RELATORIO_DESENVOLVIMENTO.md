# Relatório de desenvolvimento · Save Easy

Documento vivo: cada entrega adiciona uma seção com o que foi feito, como validar
e o que ficou pendente. Ordem: mais recente primeiro.

Legenda: ✅ no Supabase · 🟡 ainda no mock local · ⏳ pendente

---

## iOS 1.0.0 (4) · IPA local, sem envio

A build 3 não deve ser enviada. O Xcode compilou o pacote com `PERMISSION_APP_TRACKING_TRANSPARENCY=0`. O teste em Dart anterior simulava o plugin e não detectava essa ausência no executável. O manifesto SwiftPM reconheceu a chave com `PERMISSION_HANDLER_INFO_PLIST`, mas a primeira recompilação do Xcode ainda omitiu o vínculo. A versão final chama o AppTrackingTransparency diretamente em Swift, usando o canal `br.com.saveeasy.app/tracking`.

- **Build reproduzível** — `tool/build_ios.sh 4` exporta o caminho absoluto do plist, compila e verifica a IPA sem upload. Para validar separadamente, use `tool/check_ios.sh build/ios/ipa/saveeasy2026.ipa 4`. O script confere assinatura, identificador, número, descrições e referência ao ATTrackingManager. SHA-256 da IPA validada localmente neste ciclo: `69df8d09e036d5a3ca082cdcb2b5aac58e13156d7713b486756cd8bfc6abf159`.
- **Anúncios** — a barra solicita autorização com o app ativo. No iOS, só carrega o Google após autorização e liberação do UMP. Recusa ou revogação desabilita o banner do Google e mantém as campanhas diretas. Android também consulta UMP nas próximas compilações. A versão Alpha já enviada permanece igual.
- **Simulação iOS** — compras, inscrições, campanhas e doações mostram cálculos locais. Não há aprovação simulada no servidor, criação de pedido, repasse nem conversão de moedas pelo fundo no iOS. As demais plataformas continuam no sandbox anterior. Para venda futura, separar entrega física, recursos digitais e arrecadação conforme as [diretrizes da Apple](https://developer.apple.com/app-store/review/guidelines/#payments).
- **Validação** — análise estática limpa e 71 testes aprovados, incluindo recusa, consentimento, revogação e bloqueio de checkout. Sem iPhone físico conectado. Validar em aparelho com anúncios de teste e conta autorizada, conferir a recusa com as campanhas locais e revogar em Ajustes antes de retornar ao app. O Xcode ainda alerta sobre a imagem de inicialização padrão.
- **Antes de enviar** — conferir rótulo de privacidade e política com os [dados do AdMob](https://developers.google.com/admob/ios/privacy/data-disclosure), completar a conformidade de exportação da build selecionada e descrever a simulação nas notas da revisão. A build 3 e a nova IPA não foram enviadas.

---

## Lojas · 1.0.0 (2) · teste fechado em análise no Google

- **Google Play** — 14 alterações enviadas. A análise automática inicial terminou e a visão geral confirmou que o Google está revisando as alterações. Faixa Alpha, Brasil, lista wbc testers. Isso ainda não libera a produção. Verificar adesões após aprovação e acompanhar o mínimo de 12 participantes por 14 dias.
- **Segurança infantil** — [padrões e instruções de denúncia](https://www.vihangel.com.br/projetos/save-easy/seguranca-infantil) publicados e vinculados a suporte e privacidade. Declaração e contato salvos no Play após confirmação da NeuroCode.
- **App Store Connect** — build 2 processada, três imagens para iPhone e três para iPad, URLs de suporte e privacidade, copyright 2026 NeuroCode, direitos sobre conteúdo de terceiros, preço gratuito, somente Brasil e classificação calculada +13. O público do Play foi configurado anteriormente como 18+. Reavaliar essa diferença antes do lançamento.
- **Acesso da revisão** — conta exclusiva com perfil pessoal de demonstração em Cuiabá. Autenticação e leitura do perfil retornaram HTTP 200. Sessão de teste encerrada. Credenciais inseridas nos campos privados da Apple e excluídas dos arquivos temporários.
- **Privacidade iOS** — rascunho de 12 categorias com finalidades e vínculo ao perfil. Rever o rascunho antes da publicação conforme a build escolhida. A build 2 inclui a declaração de rastreamento e inicializa AdMob. A análise do código não encontrou solicitação de autorização de rastreamento. Confirmar práticas dos SDKs e resolver a conformidade de exportação antes do envio.
- **Pagamentos** — o Supabase retornou modo sandbox. A build 2 oferece confirmação simulada no checkout. Usar apenas no teste fechado. Validar configurações e restringir a simulação no servidor antes de expor a produção. Não foram alteradas as configurações de pagamento compartilhadas.

---

## Migration 12 · regras da avaliação no banco (19/11/2026) — ⏳ rodar no Supabase

Arquivo: `supabase/migrations/20261119000012_ihc_regras.sql`. **Não apaga nem
altera publicações.** Validada num Postgres local com todas as migrations
anteriores (1–11) e testes de cada regra.

| Regra | Como | Teste local |
| --- | --- | --- |
| Campanha encerrada não recebe doação | Gatilho em `payments` (Pix, antes de cobrar) e em `donations` (moedas) | Encerrada → recusa; "termina hoje" → aceita |
| Autor não doa nem participa da própria publicação | Mesmos gatilhos + gatilho em `participations` | Recusa com mensagem |
| Check-in só a partir do dia | Gatilho em `participations` ao marcar presença | Evento daqui a 5 dias → recusa; hoje → aceita |
| Selo de verificação | `post_json` devolve `authorVerified` | false / true conforme o perfil |
| Objetivo diário | "Compartilhe 1 boa ação" → "Publique 1 story" | Atualizado |

Datas no fuso de Cuiabá; a campanha aceita doações até o fim do dia de
encerramento (igual ao app). Pagamentos criados antes do encerramento continuam
sendo entregues.

**Como rodar:** Supabase → SQL Editor → New query → colar o conteúdo do arquivo →
Run. Depois, abrir uma campanha de organização não verificada no app: aparece
"Organização ainda não verificada pela equipe do Save Easy".

---

## Avaliação de IHC · 2ª versão (testes funcionais) (19/11/2026)

Base: `SaveEasy_Avaliacao_IHC (1).pdf` (31 problemas). A avaliação foi feita em
18/11, antes das correções da seção abaixo; os itens já resolvidos lá estão
marcados como "já corrigido".

| # | Problema | Situação |
| --- | --- | --- |
| 1, 2, 7, 8, 10, 11, 12, 19, 20, 22, 23, 28, 29 | (mesmos da 1ª versão) | Já corrigido em 18/11 |
| 3 | Filtro por categoria não funciona | No computador os chips ficam todos visíveis (na faixa rolável o clique com mouse podia virar arrasto); chip marcado com ✓ e mensagem quando a categoria está vazia |
| 4 | Compartilhar falha no navegador | Se o navegador bloquear a cópia, abre uma janela com o link para copiar; a contagem não derruba mais a ação. ⚠️ O objetivo "Compartilhe 1 boa ação" na verdade conta **stories** (texto no banco: "Publique um story hoje") — renomear no banco |
| 5 | Autor doa/participa/faz check-in na própria publicação | No app: autor vê "Você organiza esta campanha/publicação" no lugar de Doar/Participar; tela de doar bloqueia o autor; check-in do organizador só a partir do dia da publicação |
| 6 | Comunidade não verificada recebe doação | ⏳ Pendente: precisa do status de verificação do autor no JSON da publicação (mudança no banco) para mostrar o selo "não verificada" |
| 9 | Fuso horário | Já corrigido (exibição local e gravação em UTC); calendário abre em hoje |
| 13 | Vagas da Atividade | "X de Y vagas preenchidas" em Atividade e Evento |
| 14 | Validação só no rodapé | ⏳ Pendente (mudança maior no formulário) |
| 15 | Campo Tag não aceita texto | O texto vira tag com Enter, vírgula, botão "+" ou ao sair do campo |
| 16 | Contador de comentários diverge | Detalhe usa o mesmo total dos cartões |
| 17 | Ícones/texto somem sobre foto clara | Degradê escuro no topo da capa; story mais escurecido e texto com sombra |
| 18 | Relógio analógico | Horário abre para digitar (hh:mm) |
| 21 | Pronomes para Comunidade/Empresa | Escondidos em Editar perfil para empresa e comunidade |
| 24 | Enter não envia comentário | Não reproduzido: o campo já envia com Enter (igual ao chat) |
| 25 | "1 participantes" | Singular/plural tratado |
| 26 | Próprio story abre "Novo story" | Tocar no avatar abre o story publicado; o "+" cria outro |
| 27 | Resgatar selo sem saldo | Botão desativado com "Faltam N moedas" |
| 30 | Contato do encarregado (LGPD) | ⏳ Falta o e-mail |
| 31 | Conteúdo de teste no feed | ⏳ Apagar pelo painel do Supabase (inclui o conteúdo "[TESTE IHC]" criado na avaliação) |
| — | Loja sem "fora de venda" | Selo "Fora de venda" na Minha loja |

**Regras no servidor (não alteradas):** bloquear doação em campanha encerrada,
recompensas do autor na própria publicação e check-in antes da data também no
banco. Hoje o app impede; o banco ainda aceitaria uma chamada direta.

Testes: 68 passando (novos: campo Tag e compartilhamento com bloqueio da área de transferência).

---

## Correções da avaliação de IHC (GenderMag + AgeMag) (18/11/2026)

Base: relatório `SaveEasy_Avaliacao_IHC.pdf` (17 problemas priorizados).

| # | Problema (severidade) | O que foi feito |
| --- | --- | --- |
| 1 | Campanha encerrada aceitava doação (4) | Botão vira "Campanha encerrada" (desativado) com explicação; a tela de doar também bloqueia por link direto. A campanha aceita doações até o fim do dia de encerramento, e o selo "Encerrada" usa a mesma regra |
| 2 | Atividade sem data/horário (4) | Campos "Data e hora de início" (obrigatório) e "Término (opcional)"; o detalhe mostra a data e as vagas preenchidas |
| 3 | Menu sem nomes / leitor de tela (3) | Tablet: nome embaixo de cada ícone; desktop já mostrava. Acessibilidade da web ligada desde o início (`ensureSemantics`) |
| 4 | Itens do menu sumiam (3) | Grupos (Sua conta / Gestão / Mais) e "Configurações" fixo no rodapé do menu |
| 5 | Recomendados com eventos passados; horários 04:57 (3) | Destaques só com o que está aberto. **Fuso corrigido**: as datas vindas do banco eram mostradas em UTC e as escolhidas no formulário eram gravadas sem fuso; agora mostra no horário local e envia em UTC |
| 6 | Nascimento abria em 2008 (3) | Abre para digitar dd/mm/aaaa (com opção de calendário por ano) |
| 7 | Link dos termos não abria (3) | Caixa e link separados; o texto abre num painel com "Li e concordo" |
| 8 | Verificação escondida (3) | Aviso "Verifique sua conta" no Início, no Painel financeiro e no anúncio para empresa/comunidade/influenciador não verificados |
| 9 | Tipos de publicação parecidos (2) | Descrições pelo objetivo ("Quero reunir pessoas numa data…", "Quero chamar voluntários com vagas…") e Atividade ao lado de Evento |
| 10 | Números da Transparência (2) | Quadro "Como ler estes números" explicando total doado × saída do fundo × entradas |
| 11 | Pronome pré-selecionado (2) | Nada marcado por padrão e opção "Prefiro não informar" (cadastro e editar perfil) |
| 12 | Aviso de análise do anúncio miúdo (2) | Aviso destacado **antes** do botão Pagar, com prazo e link para verificar |
| 13 | Textos cinza-claro (2) | Cor de texto auxiliar `#676B7B` (5,3:1, WCAG AA); rótulos dos campos maiores e mais escuros |
| 14 | "Nome da empresarial" (1) | "Nome da empresa" / "Nome da comunidade" / "Nome ou nome artístico" |
| 15 | "SavEasy" × "Save Easy" (1) | Padronizado "Save Easy" |
| — | Repasse desativado sem motivo | Explica o mínimo de R$ 10 e que o repasse exige conta verificada |

### Ficou pendente (precisa de você ou de mudança no banco)
- **#16 Contato do encarregado de dados (LGPD)** nas páginas de privacidade e exclusão: falta o e-mail de contato.
- **#17 Conteúdo "[teste]" no feed**: são dados no banco de produção; precisa apagar pelo painel do Supabase (o acesso SQL por aqui foi negado).
- O bloqueio de doação em campanha encerrada está no app; para garantir também no servidor, falta uma regra na função de doação do banco (não alterei regras do banco).

Testes: 63 passando (novos: campanha encerrada/destaques/fuso e link dos termos).

---

## Reestruturação visual da web (18/11/2026)

- App logado no desktop centralizado num contêiner de até 1360 px (antes se
  espalhava pela tela inteira em monitores largos), com menu lateral novo:
  botão "Criar publicação", grupos, item atual destacado e cartão do usuário.
- Cabeçalhos à esquerda no desktop; boas-vindas virou página de entrada;
  login/cadastro com painel laranja da marca; feed, criar publicação e
  mensagens ajustados. Detalhes e tabela antes/depois em
  [ADAPTACAO_WEB.md](ADAPTACAO_WEB.md#reestruturação-visual--18112026).
- Celular sem mudanças. 56 testes passando; sem erros no console.

---

## Revisão visual da autenticação web (11/10/2026)

- Novo `WebAuthLayout`, ativado somente por `kIsWeb`: composição com largura
  máxima de 1000 px no desktop e formulário de aproximadamente 428 px; em
  tablet/celular web, uma coluna centralizada.
- Marca de 36 px, ícones de 20–22 px, campos/botões consistentes e títulos
  específicos para login, cadastro, código e nova senha.
- Removidos os cabeçalhos ilustrados de celular desta apresentação web;
  painel de marca discreto, fundo neutro e formulário branco com borda suave.
- Tema dos campos/botões limitado ao formulário web. O layout nativo e as
  regras de autenticação permanecem iguais.
- Validação: 49 testes de regressão e quatro testes do layout web em
  360/768/1024/1440 px com texto 1,3× passaram.

---

## Fechamento da entrega web (11/10/2026)

- Retomada sobre `b81beec`, preservando as alterações posteriores de tema e login.
- **49 testes passaram** na versão atual, incluindo os cinco tamanhos de viewport,
  fontes 1,0×/1,3×, seletores adaptativos e preservação de rascunho ao redimensionar.
- `flutter analyze`: sem problemas.
- A entrega web está incluída em `e35d601`; não foi necessário recriar o commit.
- Publicação preparada pelo script `tool/deploy_pages.sh`, usando o backend padrão
  Supabase e a base `/saveasy/`. O build mock usado na validação local não é publicado.
- Este fechamento conclui a primeira entrega de adaptação web. A matriz em
  `ADAPTACAO_WEB.md` continua registrando as melhorias restantes do planejamento.

---

## Adaptação web · primeira entrega (10/10/2026)

**Entrega parcial do planejamento web.** O acompanhamento completo está em
[ADAPTACAO_WEB.md](ADAPTACAO_WEB.md#execução--10102026), incluindo as partes ainda
não implementadas. Não há alteração de schema, autenticação ou cobrança.

- Breakpoints compact/medium/expanded centralizados. A moldura de apresentação
  só aparece com `--dart-define=PHONE_FRAME=true`.
- Menu persistente de desktop/tablet envolvendo as abas e as rotas de detalhe;
  selos de mensagens/notificações e entradas conforme perfil.
- Conteúdo limitado com `AppPage`; diálogos adaptativos para checkout, denúncia,
  imagem, pessoas, termos e textos de configurações.
- Entrada em layout web; feed com sugestões, nível e anúncios na coluna lateral;
  detalhe/comentários e lista/conversa em duas áreas.
- Grades no perfil, loja, recompensas e conquistas; capa/formulário e produto/compra
  em colunas; tabelas no extrato, pedidos e denúncias.
- Stories e editor em proporção 9:16; visualizador com setas e Esc.
- Cópia efetiva do link de publicação, seleção de arquivo na web e check-in por
  código sem oferecer scanner de câmera na web.
- Loading com logo, meta tags de compartilhamento e aviso de atualização pelo
  `version.json`, com recarga escolhida pela pessoa.

### Validação

- Suíte de testes ampliada para 320×568, 360×640, 768×1024, 1280×800 e 1440×900,
  fonte 1,0×/1,3×; fixture administrativo para visitar o painel real de widgets.
- Testes dos três modos de seletor e retorno do valor escolhido; rascunho de
  publicação preservado ao redimensionar a janela.
- Build release JavaScript gerado; dry run Wasm compatível. Não foi medido ganho
  de desempenho em Wasm.
- Navegador local com backend mock: boas-vindas/login e feed em 1440 px, feed em
  768 px e publicação/comentários em 1280 px. A validação não cria dados no Supabase.

### Como validar manualmente

1. Abrir a versão web e alternar entre janela estreita, tablet e desktop.
2. Entrar, abrir publicação, carteira e configurações; conferir o menu persistente.
3. Preencher um rascunho de publicação e redimensionar sem perder o texto.
4. Abrir seletor de imagem/denúncia/termos; confirmar resultado e fechar por Esc.
5. Copiar link de um post, abrir em outra aba e verificar o destino.
6. Conferir a matriz de pendências no documento web antes de considerar o plano concluído.

---

## Cadastro simplificado (10/10/2026)
- **Confirmação de e-mail desligada** no Supabase (Authentication → Sign In /
  Providers → *Confirm email* = off). Quem cria a conta já entra direto no app
  (vai para o onboarding), sem código nem link. O app já tratava esse caso; a
  tela de código continua no código e volta a ser usada se a opção for religada.
  ⚠️ Sem confirmação, dá para cadastrar e-mails de outras pessoas ou digitados
  errado; religar antes do lançamento (junto com o SMTP, pendência 6).
- **Botões "Entrar com Google/Facebook" escondidos** no login, porque os
  provedores ainda não estão configurados (pendência 3). Para voltar a mostrar:
  build com `--dart-define=SOCIAL_LOGIN=true` (`Env.socialLogin`).

---

## Ajustes pedidos após a revisão (10/10/2026)
- **Erro que não sumia nos formulários:** depois de tocar em "Criar conta"
  com as senhas diferentes, o aviso "As senhas não conferem" ficava na tela
  mesmo depois de corrigir (parecia que o campo não aceitava a edição). Agora
  todos os formulários **revalidam enquanto a pessoa digita** quando já há um
  erro na tela, e o aviso some assim que fica certo.
- **Painel lateral (web no computador):** removido o aviso "Versão de testes,
  com foco em Cuiabá". O painel mostra só a marca e a descrição do app.
- **Termos de uso:** saiu o texto "rascunho/em elaboração"; o app mostra
  termos completos (cadastro e Configurações). ⚠️ Vale uma revisão jurídica
  antes do lançamento.
- **Adicionar ao calendário** (após confirmar presença): antes só mostrava
  "(simulado)"; agora abre o Google Agenda com título, horário, local e
  descrição do evento já preenchidos.
- Continua visível no checkout, de propósito, o aviso "Ambiente de testes:
  nenhum dinheiro real é cobrado" — ele some sozinho quando os pagamentos
  forem para produção.

---

## Revisão geral: teclado, validações e acessibilidade (09/10/2026)

### Teclado
- Tocar fora de um campo de texto **fecha o teclado** em todo o app
  (`DismissKeyboard`, no `builder` do `MaterialApp`). Tocar em outro campo ou
  em um botão continua funcionando normalmente.
- Arrastar a tela nos formulários também fecha o teclado.
- Senhas e e-mails sem corretor automático; campos longos com quebra de linha;
  "próximo"/"concluir" no teclado nas telas de login, cadastro e senha.
- **Preenchimento automático** (gerenciador de senhas do celular/navegador)
  em login, cadastro, nova senha, nome e endereço.

### Validações
| Onde | Antes | Agora |
| --- | --- | --- |
| Senha nova (cadastro, recuperar, alterar) | 8+ caracteres | 8+ caracteres **com letras e números**, sem espaço nas pontas; confirmação obrigatória |
| Login / cadastro | dava para tocar duas vezes em "Entrar" | ignora o segundo toque enquanto carrega |
| Editar perfil | @usuário aceitava espaço e símbolos | só letras, números, ponto e _ (3 a 30); nome até 60, bio até 160 |
| Valores em R$ (meta, doação, preço, planos, repasse) | "1.234,56" virava inválido | lê o formato brasileiro corretamente |
| Criar publicação | sem limite de tamanho | título 3–80, descrição até 2000, link do site validado (completa `https://`), vagas > 0 |
| Anúncio | erro do banco com título vazio | título 3–60, texto até 140, botão até 20, link validado |
| Verificação da conta | CPF/CNPJ livre | confere os **dígitos verificadores** do CPF/CNPJ e exige o nome |
| Pedir repasse | enviava sem chave Pix ou acima do saldo | botão só libera com valor válido (≤ disponível) e chave Pix |
| Planos de inscrição | salvava sem nome e com preço 0 | exige nome e preço |

### Acessibilidade
- O rótulo de cada campo agora é lido pelo leitor de tela **junto do campo**
  (antes o campo era anunciado sem nome).
- Descrição em todos os botões de ícone (enviar, salvar, compartilhar,
  fechar, voltar, menu, estrelas da avaliação, quantidade, trocar foto,
  mostrar/ocultar senha) e nos botões "Entrar com Google/Facebook".
- Curtir, comentar e compartilhar anunciam a ação e a contagem
  ("Curtir, 12 curtidas").
- "Termos de uso" é anunciado como link.

### Testes
- 41 testes passando (novos: validadores e fechamento do teclado).

---

## Ajustes e configuração dos painéis (09/10/2026)

### Feito no painel do Supabase (pelo navegador)
- **URL Configuration:** Site URL `https://vihangel.github.io/saveasy/` e
  Redirect URLs `https://vihangel.github.io/saveasy/**`,
  `http://localhost:8765/**` e `app.saveeasy://login-callback` (pendência 2 ✅).
- **Provedor de e-mail:** código de confirmação/recuperação passou de **8
  para 6 dígitos** (o app pede 6; com 8 o cadastro real não funcionaria) e
  senha mínima de **8 caracteres** (o app foi ajustado para pedir 8).
- **Senhas vazadas (pendência 4):** só existe no plano Pro do Supabase; o
  projeto está no plano Free. Fica para quando migrar de plano.
- **Templates de e-mail (pendência 1):** o Supabase só permite editar com
  **SMTP próprio** (pendência 6). Os e-mails padrão mandam só o **link** de
  confirmação (sem o código de 6 dígitos que a tela do app pede). Com o Site
  URL e os redirecionamentos já configurados, clicar no link confirma a conta
  e entra no app (web e celular). Para o código aparecer no e-mail, configure
  o SMTP (sugestão: Resend, plano gratuito) e me avise que eu edito os templates.

### Feito no AdMob (pelo navegador)
- Apps **Save Easy Android** e **Save Easy iOS** criados (ainda "não
  publicados"), cada um com o bloco de banner **"Barra inferior"**:
  - Android: app `ca-app-pub-8949237085831318~4183117070`, banner `ca-app-pub-8949237085831318/9413150610`
  - iOS: app `ca-app-pub-8949237085831318~5683901009`, banner `ca-app-pub-8949237085831318/2952876010`
- No app: o banner do AdMob aparece na barra inferior **quando não há
  campanha local** (só Android/iOS; na web segue o "Anuncie aqui"). Em modo
  debug usa os blocos de teste do Google, como exige a política do AdMob.
- **Falta da sua parte:** o AdMob mostra "Problema com pagamentos – verificar
  conta do AdSense" (dados pessoais/bancários) e, depois de publicar nas
  lojas, "Adicionar loja" em cada app para tirar o limite de veiculação.

### Ajustes no app
- Identificador do app trocado de `com.example.saveeasy2026` (as lojas
  recusam) para **`br.com.saveeasy.app`** (Android, iOS e macOS); nome
  exibido "Save Easy".
- **Deep link `app.saveeasy://login-callback`** registrado no Android
  (intent-filter) e no iOS (URL Types), necessário para login social e links
  de e-mail no celular (parte da pendência 3).
- Android compila com a API 37 (exigência do `permission_handler`); o APK
  debug foi gerado com sucesso.
- **Novas telas/funções** (antes ⏳/🟡):
  - Editor de **planos de inscrição** para comunidades (Configurações → Planos de inscrição) — item 66 ✅
  - Escolha da **capa de recompensa** em Editar perfil, exibida no perfil quando não há foto de capa — item 43 ✅
  - **Leitura do QR de check-in pela câmera** (Participantes → ícone de leitor) — item 51 ✅
- 33 testes passando, build web e Android OK.

### Pagamento: decisão pendente
Nenhum gateway está configurado ainda (o app roda em sandbox). O código das
funções de servidor está escrito para o **Mercado Pago** (recomendado: API
de Pix bem documentada, webhook pronto). **Stone** funcionaria via API da
**Pagar.me** (mesmo grupo), com pequena adaptação das duas funções.
**InfinitePay** tem API limitada para cobrança automática dentro de app
(foco em maquininha e link). Criar a conta e gerar a chave é com você.

---

## Entrega 6 · Moderação, bloqueios, verificação, painel da equipe e transparência (08/10/2026)

### Resumo
- Migration `20261008000011_moderation_admin.sql` (aplicada). **Com ela, as
  6 entregas do roadmap estão concluídas** (ver "Situação geral" abaixo).
- Denunciar post, comentário, perfil, conversa e story.
- Bloquear perfis: some do feed, não dá para seguir, comentar nem mandar
  mensagem (vale nos dois sentidos, garantido no banco por trigger).
- Suspensão temporária de contas (não publicam, comentam nem conversam).
- Pedido de verificação com foto do documento em bucket **privado**.
- **Painel da equipe** (admin/moderador): resumo, denúncias (arquivar,
  remover, remover + suspender), verificações (abrir documento por link
  temporário, aprovar/recusar), anúncios em análise (aprovar ou recusar com
  reembolso e estorno do fundo) e repasses (pago/recusado).
- **Página pública de transparência** (`/transparencia`, abre sem login):
  saldo e movimentações do fundo, total doado, campanhas, ações, voluntários
  e quanto veio de anúncios.
- 33 testes automatizados (moderação + 4 rotas novas no overflow).

### Banco (o que entrou)
| Área | Tabelas | Regras principais |
| --- | --- | --- |
| Denúncias | `reports` | 1 denúncia aberta por pessoa e alvo; quem denunciou fica anônimo para o autor; resolver vale para todas as denúncias do mesmo alvo e notifica o autor |
| Bloqueios | `blocks` | Desfaz o "seguir" dos dois lados; feed sem os bloqueados; triggers barram seguir, comentar e mensagem direta |
| Suspensão | `profiles.suspended_until` | Só a equipe altera; triggers barram post, story, comentário, mensagem; posts do suspenso saem do feed |
| Verificação | `verification_requests` + bucket `verification-docs` | Só contas não pessoais; documento visível só ao dono e à equipe; aprovar marca `verified` (anúncio imediato e repasses) |
| Equipe | `profiles.role` (admin/moderator) | Todas as RPCs do painel checam a função no banco; o app só mostra o menu |

### Funcionalidades e como validar

| # | Funcionalidade | Status | Como validar |
| --- | --- | :-: | --- |
| 85 | Denunciar publicação | ✅ | Detalhe de post de outra pessoa → bandeira → motivo → Enviar |
| 86 | Denunciar comentário / story / perfil / conversa | ✅ | "Denunciar" no comentário; bandeira no story; ⋮ no perfil e no chat |
| 87 | Bloquear e desbloquear | ✅ | ⋮ no perfil ou no chat; Configurações → Perfis bloqueados |
| 88 | Pedir verificação | ✅ | Conta comunidade/empresa/influenciador: Configurações → Verificação da conta |
| 89 | Painel da equipe | ✅ | Configurações → Painel da equipe (só `role` admin/moderator) |
| 90 | Resolver denúncia | ✅ | Painel → Denúncias → Arquivar / Remover / Remover e suspender |
| 91 | Aprovar verificação, anúncio e repasse | ✅ | Abas Verificações, Anúncios e Repasses |
| 92 | Transparência pública | ✅ | `/transparencia` (também em Configurações → Transparência) |
| 93 | Recurso/contestação do autor | ⏳ | Hoje o autor recebe a notificação; o recurso é pelo suporte |
| 94 | Filtro automático de palavrões/links | ⏳ | Fora desta rodada |

### Validação feita
No navegador: denúncia do post "Equipamentos para brigadistas" com motivo
"Informação falsa" → conta de teste promovida a admin **só durante a
validação** → painel mostrou a denúncia com prévia do conteúdo → arquivada →
conta voltou para `user` (conferido: nenhum perfil com papel de equipe) →
página de transparência. No SQL: denúncia duplicada ignorada, painel negado
para usuário comum, bloqueio barrando seguir e mensagem e tirando a pessoa do
feed, remoção + suspensão (post escondido, autor suspenso, notificado),
verificação aprovada e transparência como `anon`.

### Pendências de configuração (novas)
10. **Definir a equipe**: no SQL Editor, `update profiles set role = 'admin'
    where username = '...'` para quem vai moderar. Nunca dar papel de
    equipe à conta de teste (a senha dela está no repositório).

### Decisões tomadas nesta entrega (validar)
- Suspensão padrão de 7 dias (a moderação pode mudar por denúncia).
- Recusar anúncio reembolsa o pagamento e tira do fundo os 30% que tinham entrado.
- Transparência mostra só números agregados e movimentações do fundo (sem nomes).

---

## Situação geral (fim do roadmap)

| Fase do roadmap | Entrega | Situação |
| --- | --- | --- |
| 1 · Conta e perfil | 1, 6 | ✅ (login social depende da pendência 3) |
| 2 · Publicações | 1, 3 | ✅ |
| 3 · Participação e gamificação | 3 | ✅ (QR lido pela câmera ⏳) |
| 4 · Stories, mensagens, notificações | 2 | ✅ (push depende da pendência 7) |
| 5 · Dinheiro | 4 | ✅ em sandbox (dinheiro real depende da pendência 8) |
| 6 · Monetização com empresas | 5 | ✅ (AdMob e relatório ESG ⏳) |
| 7 · Loja | 4 | ✅ |
| 8 · Plataforma (admin, moderação, transparência) | 6 | ✅ (publicação nas lojas ⏳) |

**O que falta para lançar** (todas fora do código ou dependem de contas/credenciais):
pendências 1–10 acima (e-mail com código, URLs, Google/Facebook, senhas
vazadas, remover contas de teste/demo, SMTP, push/Firebase, gateway de
pagamento + compras no app, AdMob, definir a equipe), mais publicar os apps
nas lojas (Apple/Google) e um projeto Supabase separado para produção.

---

## Entrega 5 · Anúncios (08/10/2026)

### Resumo
- Migration `20261008000010_ads.sql` (aplicada).
- Três formatos: **barra de anúncio** (fixa acima do menu inferior),
  **post impulsionado** (no meio do feed, marcado "Patrocinado") e **story
  patrocinado** (quem assiste ganha moedas, regra da Entrega 2).
- **Gerenciador de anúncios** (menu → Anúncios, para empresa/influenciador/
  comunidade): orçamento ao vivo, pagamento pelo checkout Pix, métricas
  (impressões, cliques, CTR), pausar/retomar.
- **30% de cada anúncio vai para o fundo de doações** (automático).
- Campanhas de conta verificada entram no ar ao pagar; as demais vão para
  análise (aprovação no painel admin da Entrega 6).
- Webhook do gateway passa por `fulfill_payment_from_gateway` (só `service_role`).
- 32 testes automatizados (orçamento/criação de campanha + 2 rotas no overflow).

### Banco (o que entrou)
| Área | Tabelas | Regras principais |
| --- | --- | --- |
| Preço | `private.settings` | Diária: barra R$ 9,90, post R$ 14,90, story R$ 7,90. Semanal −15%, mensal −30%. +30% por cidade extra |
| Campanhas | `ad_campaigns` | Só empresa, influenciador e comunidade. Post impulsionado exige publicação própria. Status: aguardando pagamento → em análise/ativa → pausada/encerrada (cron a cada 30 min) |
| Métricas | `ad_events` | Impressão conta 1× por pessoa/campanha por hora; clique sempre |
| Veiculação | — | `next_ads`: ativa, da mesma UF e das cidades escolhidas, nunca o próprio anúncio, ordem aleatória |

### Funcionalidades e como validar

| # | Funcionalidade | Status | Como validar |
| --- | --- | :-: | --- |
| 74 | Barra de anúncio no app | ✅ | Início: "Ecoponto da Av. do CPA · Ver endereço" acima do menu. X fecha até reabrir o app |
| 75 | "Anuncie aqui" quando não há anúncio | ✅ | Só para contas que podem anunciar |
| 76 | Post impulsionado no feed | ✅ | Rolar o feed: card "Patrocinado" do Abrigo Patas do Coxipó |
| 77 | Story patrocinado | ✅ | Ao ativar uma campanha "story", ela vira story de propaganda |
| 78 | Criar campanha com orçamento ao vivo | ✅ | Conta empresa/comunidade: Menu → Anúncios → Nova campanha |
| 79 | Pagar campanha (Pix sandbox) | ✅ | Ao final do formulário, ou "Pagar" na lista |
| 80 | Métricas, pausar e retomar | ✅ | Lista de campanhas |
| 81 | 30% para o fundo de doações | ✅ | `fund_ledger` com `ad_share` após o pagamento |
| 82 | Aprovar/recusar campanhas em análise | ⏳ | Painel admin (Entrega 6) |
| 83 | AdMob como reserva | ⏳ | Pendência 9 (precisa de conta AdMob e só vale no app mobile) |
| 84 | Relatório de impacto (PDF) para empresas | ⏳ | Fora desta rodada |

### Validação feita
No navegador: barra com a campanha da EcoCuiabá acima do menu (sem conflito
com o botão "+") e post patrocinado no feed; impressões registradas no banco
uma única vez apesar de várias recargas. No SQL (conta EcoCuiabá): orçamento
semanal com 2 cidades (R$ 76,58), criação, cobrança, pagamento sandbox →
campanha ativa por 7 dias (conta verificada), fundo +30%, veiculação para a
conta de teste, métricas de impressão (com limite) e clique, e recusa para
conta pessoal.

### Pendências de configuração (novas)
9. **AdMob** (opcional, só Android/iOS): criar conta e unidades de anúncio;
   usar como reserva quando não houver campanha local na barra.

### Decisões tomadas nesta entrega (validar)
- Preços iniciais e descontos acima (configuráveis no banco).
- Comunidades e influenciadores também podem anunciar (não só empresas).
- Anúncio da barra pode ser fechado pela pessoa (some até reabrir o app).

---

## Entrega 4 · Pagamentos (sandbox), doações, inscrições e loja (08/10/2026)

### Resumo
- Migration `20261008000009_payments_store.sql` (aplicada).
- Acabou o "saldo fictício" da carteira: tudo em R$ passa por **cobrança Pix**
  criada no banco (o valor é calculado no servidor). Hoje o ambiente está em
  **sandbox**: o checkout mostra QR/copia-e-cola e um botão "Simular pagamento
  aprovado". Em produção a confirmação vem só do gateway (webhook).
- Doação com **dinheiro** (Pix) ou com **moedas** (pagas pelo fundo de doações).
- Pacotes de moedas, inscrições em comunidades com planos do banco, loja com
  pedidos, estoque, avaliações e gestão do vendedor, painel financeiro com
  pedido de repasse.
- Edge Functions prontas no repositório (`supabase/functions/payment-pix`,
  `payment-webhook`) para Mercado Pago, **não publicadas** (precisam de credenciais).
- 31 testes automatizados (carteira reescrita + 4 rotas novas no overflow).

### Banco (o que entrou)
| Área | Tabelas | Regras principais |
| --- | --- | --- |
| Configuração | `private.settings` | `payments_mode` (sandbox/live), `coins_per_real` (100), `platform_fee_percent` (0), `min_reward_donation` (R$ 5) |
| Pagamentos | `payments` | Valor e descrição definidos pelo banco. Status pending → paid/expired/refunded. Entrega idempotente (`private.fulfill_payment`). Pix expira em 30 min (cron) |
| Doações | `donations` | Soma no "arrecadado" do post. Recompensa só a partir de R$ 5 e 1× por dia por campanha (evita farm de moedas com doações de R$ 1) |
| Fundo de doações | `fund_ledger` | Aporte inicial de R$ 500. Doação com moedas: 100 moedas = R$ 1 pagos pelo fundo; recusa se o fundo não tiver saldo. Recebe 30% dos anúncios na Entrega 5 |
| Moedas | `coin_packages` | 1.000 / 2.500 / 5.000 moedas (R$ 4,99 / 11,99 / 24,90) |
| Inscrições | `subscription_plans`, `community_subscriptions` | Toda comunidade ganha Mensal (R$ 9,90) e Anual (R$ 99) automaticamente; pode editar. Renovar soma o período; cancelar mantém até o fim do período. +50 moedas/+80 XP na 1ª inscrição |
| Loja | `products`, `orders`, `product_reviews` | Só comunidade e empresa vendem. Pedido nasce "aguardando pagamento"; pago baixa o estoque e dá +20 moedas/+30 XP. Vendedor marca enviado/entregue ou cancela (reembolso). Só quem comprou avalia (média automática) |
| Repasses | `payouts` | Só contas verificadas, mínimo R$ 10, até o disponível (doações + inscrições + vendas − taxa − repasses) |

### Funcionalidades e como validar

| # | Funcionalidade | Status | Como validar |
| --- | --- | :-: | --- |
| 56 | Checkout Pix (QR + copia e cola) | ✅ | Qualquer pagamento abre a folha "Pagar com Pix" |
| 57 | Simular pagamento aprovado (sandbox) | ✅ | Botão na folha; só funciona com `payments_mode = sandbox` |
| 58 | Pix real (Mercado Pago) | ⏳ | Pendência 8: credenciais + publicar as Edge Functions + trocar para `live` |
| 59 | Cartão de crédito / IAP nas lojas | ⏳ | Pendência 8; moedas no iOS/Android exigem compra no app (ver PRODUTO §6.4) |
| 60 | Doar com Pix | ✅ | Post de doação → Doar → valor → pagar. Arrecadado sobe; +moedas se ≥ R$ 5 |
| 61 | Doar com moedas | ✅ | Doar → aba Moedas → 100/500/1.000. Mostra a conversão e o saldo do fundo |
| 62 | Comprar pacote de moedas | ✅ | Carteira → Comprar moedas |
| 63 | Extrato com moedas e R$ | ✅ | Carteira → Histórico |
| 64 | Inscrever-se numa comunidade | ✅ | Perfil de comunidade → Inscrever-se → plano → pagar |
| 65 | Cancelar renovação | ✅ | Mesma tela, depois de inscrito |
| 66 | Editar planos (comunidade) | 🟡 | RPC `save_subscription_plan` pronta; falta a tela |
| 67 | Loja: vitrine, detalhe, avaliações | ✅ | Menu → Loja |
| 68 | Comprar produto (quantidade + endereço) | ✅ | Produto → Comprar → pagar. Estoque baixa |
| 69 | Meus pedidos + avaliar | ✅ | Loja → ícone de pedidos (ou Carteira → Meus pedidos) |
| 70 | Minha loja: criar/editar/remover produto | ✅ | Conta comunidade/empresa: Loja → ícone de loja → + Produto |
| 71 | Vendas: enviado / entregue / cancelar com reembolso | ✅ | Pedidos → aba Vendas |
| 72 | Painel financeiro + pedido de repasse | ✅ | Carteira → Painel financeiro (contas não pessoais) |
| 73 | Pagar repasses (admin) | ⏳ | Entra no painel admin da Entrega 6 |

### Validação feita
No navegador (conta de teste): doação de R$ 20 por Pix sandbox na "Cirurgia
da Mel" → tela de agradecimento com +50 moedas/+100 XP → loja → Camiseta →
quantidade/endereço → Pix → "Compra realizada" (estoque 30 → 29) → Carteira
com o extrato em R$ e moedas → Meus pedidos com "Avaliar" → planos de
inscrição do Instituto Pantanal Vivo. No SQL: confirmação repetida não
credita de novo, pacote de moedas, doação com moedas debitando o fundo,
inscrição com período, pedido → enviado, avaliação, painel financeiro do
vendedor e saldo do fundo.

### Pendências de configuração (novas)
8. **Gateway de pagamento** (sugestão: Mercado Pago, Pix com taxa baixa):
   criar conta PJ, gerar `MP_ACCESS_TOKEN`, cadastrar como secret das Edge
   Functions, publicar `payment-pix` e `payment-webhook` (esta com
   `verify_jwt = false`), configurar a URL do webhook no painel do Mercado
   Pago e só então mudar `private.settings.payments_mode` para `live`.
   Para moedas no iOS/Android, configurar compras no app (App Store/Play) —
   Pix no app para bens digitais não é permitido pelas lojas.

### Decisões tomadas nesta entrega (validar)
- **100 moedas = R$ 1** no fundo de doações; o fundo começa com R$ 500 da plataforma.
- Doação em dinheiro só dá moedas/XP a partir de **R$ 5** e uma vez por dia por campanha.
- Taxa da plataforma **0%** por enquanto (configurável).
- Planos padrão de toda comunidade: Mensal R$ 9,90 e Anual R$ 99.
- Benefícios da inscrição foram reescritos para só prometer o que existe.

### Problemas conhecidos
- O saldo em R$ antigo do modo mock deixou de existir na interface (no modo mock tudo é sandbox).

---

## Entrega 3 · Gamificação, convites e extras das ações (08/10/2026)

### Resumo
- Migration `20261008000008_gamification.sql` (aplicada).
- Recompensas e conquistas saíram do mock: catálogo, resgate, equipar e
  progresso calculados no banco.
- Novas telas: **Convide amigos**, **Participantes** (com check-in),
  **Pedidos do item** e **Atividades** (currículo + álbum). As abas
  Currículo/Álbum do perfil passaram a usar os dados reais.
- O detalhe da publicação ganhou: pessoas marcadas, participantes, "Meu
  check-in" (QR + código), atualizações da campanha, fotos de quem participou
  e "Quero receber" (doação de itens).
- 30 testes automatizados (3 novos + 4 rotas novas no teste de overflow).

### Banco (o que entrou)
| Área | Tabelas | Regras principais |
| --- | --- | --- |
| Recompensas | `rewards`, `user_rewards` | Catálogo no banco (13 itens, patrocinadores de Cuiabá). Resgate debita moedas pelo livro-razão. Equipar: 1 título, até 3 selos, 1 capa |
| Conquistas | `achievements`, `achievement_claims` | Diárias, semanais e gerais. O progresso é **contado no banco** (curtidas, comentários, stories, posts, participações, ações de meio ambiente, doações, convites, seguidos). Resgate 1× por período (fuso de Cuiabá) |
| Convites | `invites` | Código pessoal. Quem entra: +100 moedas (até 30 dias após o cadastro). Quem convida: +50 moedas/+20 XP na hora e **+1.000** quando o convidado chega ao nível 20 (trigger) |
| Check-in | `participations.checked_in_at` | Participante mostra QR/código de 6 caracteres; organizador digita o código ou marca Presente/Faltou. Presença dá +10 XP (uma vez) |
| Fotos | `post_photos` | Só autor ou quem confirmou presença envia. Viram o álbum do perfil |
| Atualizações | `post_updates` | Só o autor publica; avisa participantes e interessados (notificação) |
| Doação de itens | `item_requests` | Pedido → aceito/recusado → entregue. Entregue dá a recompensa do post a quem doou (1× por pedido) |
| Marcar pessoas | `post_mentions` | Até 20 por post; marcados recebem notificação |

RPCs novas: `rewards_catalog`, `rewards_by_ids`, `redeem_reward`,
`equip_rewards`, `my_achievements`, `claim_achievement`, `my_invite`,
`redeem_invite`, `action_resume`, `post_participants`, `my_checkin_code`,
`check_in`, `post_photos_list`, `add_post_photo`, `delete_post_photo`,
`profile_album`, `post_updates_list`, `add_post_update`,
`item_requests_for_post`, `request_item`, `update_item_request`,
`set_post_mentions`, `post_mentions_list`, `post_extras`.

### Funcionalidades e como validar

| # | Funcionalidade | Status | Como validar |
| --- | --- | :-: | --- |
| 40 | Catálogo de recompensas do banco | ✅ | Menu → Recompensas |
| 41 | Resgatar recompensa com moedas | ✅ | Abrir um item → Resgatar. Saldo cai; de novo mostra "Você já possui" |
| 42 | Equipar título e até 3 selos | ✅ | Editar perfil → escolher → Salvar. Aparece no perfil para todos |
| 43 | Equipar capa | 🟡 | O banco aceita (`p_cover_id`), mas a tela ainda não tem seletor de capa-recompensa |
| 44 | Conquistas diárias/semanais/gerais com progresso real | ✅ | Comentar algo → "Comente em 1 publicação" fica 1/1 → Resgatar (+10) |
| 45 | Convide amigos (código, copiar convite, usar código) | ✅ | Menu → Convide amigos. Com outra conta nova, usar o código |
| 46 | Recompensa de convite no nível 20 | ✅ | Automática (trigger); conferível em `coin_ledger` |
| 47 | Currículo de ações com filtro de período | ✅ | Perfil → aba Currículo (7 dias / 30 dias / 12 meses / tudo) |
| 48 | Álbum (fotos enviadas nas ações) | ✅ | Perfil → aba Álbum |
| 49 | Lista de participantes | ✅ | Detalhe de evento → Participantes → Ver todos |
| 50 | Check-in por QR/código | ✅ | Participante: "Meu check-in". Organizador: Participantes → digitar o código ou marcar Presente |
| 51 | Leitura do QR pela câmera | ⏳ | Hoje o organizador digita o código de 6 caracteres |
| 52 | Fotos de quem participou | ✅ | Detalhe → "Fotos de quem participou" → Adicionar. Segurar a foto remove |
| 53 | Atualizações de campanha | ✅ | Autor: detalhe → Atualizações → Publicar. Interessados recebem notificação |
| 54 | Doação de itens | ✅ | Post de atividade "doação de itens" → "Quero receber". Autor: Pedidos → Aceitar → Marcar entregue |
| 55 | Marcar pessoas na publicação | ✅ | Criar/editar publicação → "Marcar pessoas". Marcados recebem notificação |

### Validação feita (navegador, contra o Supabase real)
Detalhe do mutirão: participantes e "Meu check-in" com QR → lista de
participantes → catálogo de recompensas → resgate do selo Café Solidário
(1.155 → 755 moedas) → equipado em Editar perfil e exibido no perfil →
conquista diária resgatada (+10 moedas, +5 XP) → convite com código →
currículo com o mutirão. No SQL: check-in pelo código (+10 XP uma vez),
atualização notificando 4 pessoas, marcação, pedido → entrega com recompensa
para quem doou, convite (+100/+50), resgate duplicado e sem saldo recusados.
A conta de teste recebeu +1.000 moedas (`admin_adjustment`) para validar o resgate.

### Decisões tomadas nesta entrega (validar)
- "Compartilhe 1 boa ação" (diária) conta **stories publicados** no dia.
- Convite só vale nos primeiros 30 dias de conta; quem convida ganha 50 na
  hora (o protótipo falava em 250 sem regra; o banner foi corrigido).
- Doação de itens recompensa quem **doa** quando o item é entregue.
- Recompensas renomeadas para temas de Cuiabá/MT (Pantanal, Chapada,
  Guardião do Pantanal, Doador de Sangue).

### Problemas conhecidos
- Os itens resgatados no modo mock antes desta entrega não migram (só valia localmente).

---

## Entrega 2 · Stories, mensagens em tempo real e notificações (08/10/2026)

### Resumo
- Migration `20261008000007_stories_chat_notifications.sql` (aplicada).
- Stories, chat e notificações saíram do mock: no modo Supabase tudo vem do banco.
- **Tempo real** (Supabase Realtime): mensagens novas aparecem na conversa
  aberta, a lista de conversas se atualiza e os selos da barra inferior
  (Mensagens / Notificações) mudam sozinhos.
- Notificações **geradas pelo banco** (triggers), sem código no app.
- Lembrete automático 24h antes de evento/ação social (`pg_cron`, a cada 15 min).
- Seed com stories de Cuiabá, uma conversa direta, um grupo de comunidade e
  notificações para a conta de teste.
- 27 testes automatizados passando (3 novos: recompensa do story de anúncio,
  mensagem do Realtime sem duplicar, selos da barra).

### Banco (o que entrou)
| Área | Tabelas | Regras principais |
| --- | --- | --- |
| Stories | `stories`, `story_views` | Duram 24h. Bandeja = meus + de quem sigo + da minha cidade. 1º story do dia dá +20 moedas/+20 XP. Story de **propaganda** dá +20 moedas uma vez por story, no máx. 5 por dia. Só empresa/influenciador/comunidade publica propaganda. Expirados são apagados após 7 dias (cron) |
| Mensagens | `conversations`, `conversation_members`, `messages` | Conversa direta única por par (chave ordenada). Perfil de **comunidade** abre o **grupo** dela (a pessoa entra como membro). Só membros leem (RLS também filtra o Realtime). Não lidas por `last_read_at` |
| Notificações | `notifications` | Geradas por trigger: novo seguidor, comentário no meu post, resposta ao meu comentário, alguém vai participar, moedas recebidas, lembrete de evento (1 por pessoa e evento), sistema |

RPCs novas: `stories_tray`, `view_story`, `create_story`, `delete_story`,
`my_notifications`, `mark_notifications_read`, `unread_counts`,
`my_conversations`, `conversation`, `conversation_messages`, `message_by_id`,
`send_message`, `mark_conversation_read`, `open_conversation`,
`leave_conversation`.

### Funcionalidades e como validar

| # | Funcionalidade | Status | Como validar |
| --- | --- | :-: | --- |
| 25 | Bandeja de stories de Cuiabá | ✅ | Início → círculos no topo mostram Lu, Banco, EcoCuiabá, Instituto… |
| 26 | Story de propaganda dá moedas uma vez | ✅ | Abrir o story da EcoCuiabá → "+20 moedas". Abrir de novo não dá |
| 27 | Publicar story (+20 moedas no 1º do dia) | ✅ | "Seu story" → escrever → Publicar. O 2º do dia não dá moedas |
| 28 | Excluir o próprio story | ✅ | Abrir seu story → lixeira |
| 29 | Tocar no autor do story abre o perfil | ✅ | (antes dava "Perfil não encontrado") |
| 30 | Lista de conversas por Pessoas / Comunidades / Empresas | ✅ | Mensagens → Ana Ribeiro em Pessoas, Banco de Sangue em Comunidades |
| 31 | Conversa em **tempo real** | ✅ | Abrir a conversa em dois navegadores (duas contas) e mandar mensagem; aparece sem recarregar |
| 32 | Mensagem pelo perfil | ✅ | Perfil de alguém → ícone de mensagem. Pessoa/empresa = conversa direta; comunidade = grupo |
| 33 | Selos de não lidas na barra inferior | ✅ | Chegam/somem sozinhos; abrir a conversa zera |
| 34 | Notificações do banco, ao vivo | ✅ | Seguir alguém, comentar no post de outra conta, enviar moedas: a outra conta recebe na hora |
| 35 | Tocar na notificação | ✅ | Marca como lida e abre o post (ou o perfil de quem gerou) |
| 36 | "Ler todas" | ✅ | Zera o selo |
| 37 | Lembrete de evento (24h antes) | ✅ | Automático para quem confirmou presença; conferível em `cron.job` |
| 38 | Push no celular (fora do app) | ⏳ | Precisa de Firebase (FCM/APNs). Ver pendência 7 |
| 39 | "Online agora" nas conversas | ⏳ | Mostra o @ da pessoa no lugar; presença fica para depois |

### Validação feita (navegador, contra o Supabase real)
Feed com stories de Cuiabá e selos (4 mensagens, 2 notificações) → story da
EcoCuiabá deu +20 moedas → conversa com a Ana → mensagem enviada pelo banco
como a Ana apareceu **sem recarregar** → minha resposta não duplicou →
moedas enviadas pela Ana geraram notificação que apareceu ao vivo (selo foi
de 2 para 3) → "Ler todas" zerou → grupo do Banco de Sangue em Comunidades.
No SQL: conversa direta não duplica, membro de fora não lê mensagens (RLS),
conta pessoal não publica story de propaganda, 2º story do dia sem moedas.

### Pendências de configuração (novas)
7. **Push notifications**: criar projeto no Firebase (Android/iOS) e chave
   APNs da Apple. Depois disso, uma Edge Function envia o push a cada nova
   linha em `notifications`.

### Decisões tomadas nesta entrega (validar)
- Grupo de chat é **um por comunidade** e qualquer pessoa entra ao tocar em
  "Mensagem" no perfil. Moderação do grupo (remover membro, só admins
  falam) fica para a fase de moderação.
- Não há notificação para curtidas (evita excesso); mensagens só geram selo.
- Stories do seed duram 7 dias para a demo não ficar vazia (os reais duram 24h).
- Limite de 5 recompensas de story de propaganda por dia por pessoa.

### Problemas conhecidos
- Bloquear pessoa / denunciar conversa ainda não existe (Entrega 6).
- Conversa carrega as últimas 50 mensagens (sem "carregar mais" ainda).

---

## Entrega 1 · Fundação Supabase, conta, perfil e publicações (08/10/2026)

### Resumo
- Projeto Supabase `Saveeasy` (região `sa-east-1`, São Paulo).
- 6 migrations versionadas em `supabase/migrations/`, já aplicadas.
- Seed de demonstração com conteúdo de **Cuiabá-MT** (`supabase/seed.sql`).
- App com dois modos (`lib/app/dependencies.dart`):
  - `BACKEND=supabase` (padrão): conta, perfil, publicações, interações,
    participação e moedas no banco;
  - `BACKEND=mock`: tudo local, usado nos testes e para demo offline.
- Telas novas: cadastro com código de e-mail, completar perfil, configurações,
  seguidores/seguindo, salvos e edição/exclusão de publicação.
- 24 testes automatizados passando (inclui o detector de overflow em 3 tamanhos de tela).

### Banco (o que existe)
| Área | Tabelas | Regras principais |
| --- | --- | --- |
| Perfis | `profiles`, `profile_private`, `follows` | Perfil criado por trigger no cadastro; dados pessoais (nascimento, CEP, rua) só para o dono; colunas de sistema (moedas, XP, papel, contadores) bloqueadas para o app |
| Moedas/XP | `coin_ledger`, `xp_ledger` | Livro-razão imutável; saldo em `profiles.coins` só muda por função do banco; +100 moedas no cadastro |
| Publicações | `posts`, `post_reward_rules` | 7 tipos numa tabela com regras por tipo; recompensa definida pelo banco (não pelo autor); exclusão lógica; busca em português |
| Interações | `post_likes`, `post_interests`, `comments`, `comment_likes` | Contadores por trigger; "Tenho interesse"/salvar = seguir o post |
| Participação | `participations` | Recompensa **uma vez** por pessoa e post (corrige o bug do protótipo) |
| Storage | buckets `avatars`, `post-covers`, `stories` | Cada pessoa só escreve na própria pasta |

Funções de tela (RPC) que devolvem JSON no formato dos modelos do app:
`feed`, `post_detail`, `profile_page`, `my_profile`, `author_posts`,
`search_profiles`, `follow_list`, `my_interests`, `complete_profile`,
`update_my_profile`, `create_post`, `update_post`, `delete_post`,
`toggle_post_like`, `toggle_post_interest`, `share_post`, `add_comment`,
`toggle_comment_like`, `delete_comment`, `participate`, `cancel_participation`,
`toggle_follow`, `send_coins`, `delete_my_account`, `is_username_available`.

Verificado com SQL simulando um usuário logado: feed (popular, região,
seguindo, busca), detalhe, curtir, participar e cancelar (recompensa não
repete), enviar moedas, criar post (herda a cidade do autor), comentário,
bloqueio de alteração direta de moedas e de inserção direta de posts. Advisors
do Supabase revisados (ver "Pendências de configuração").

### Funcionalidades e como validar

| # | Funcionalidade | Status | Como validar |
| --- | --- | :-: | --- |
| 1 | Login com e-mail e senha | ✅ | Entrar com a conta de teste (abaixo). Senha errada mostra "E-mail ou senha inválidos." |
| 2 | Cadastro (e-mail, senha, termos) + código de 6 dígitos | ✅* | "Criar conta" → e-mail real → digitar o código recebido. *Depende de configurar o template do e-mail (pendência 1) |
| 3 | Completar perfil: tipo de conta → foto, nome, @, pronomes, nascimento → endereço com CEP | ✅ | Ao entrar com conta nova o app leva para o onboarding; @ repetido mostra erro; CEP preenche rua/cidade (ViaCEP); ao finalizar aparece "+100 moedas" |
| 4 | Sair do cadastro no 1º passo | ✅ | Voltar no "Tipo de conta" → diálogo → sai (a conta continua criada) |
| 5 | Recuperar senha com código de 6 dígitos | ✅* | "esqueceu a senha?" → código do e-mail → nova senha → entrar. *Pendência 1 |
| 6 | Login Google/Facebook | ⏳ | Botões ligados ao Supabase; falta configurar os provedores (pendência 3) |
| 7 | Feed: Popular / Região (Cuiabá) / Seguindo, busca e categorias | ✅ | Abas mudam a lista; "sangue" na busca acha o mutirão |
| 8 | Detalhe de publicação (post + autor + comentários numa chamada) | ✅ | Abrir qualquer card |
| 9 | Curtir, salvar ("Tenho interesse"), compartilhar | ✅ | Contadores mudam e persistem ao recarregar |
| 10 | Comentar e excluir o próprio comentário | ✅ | "Excluir" só aparece nos seus comentários |
| 11 | Participar / cancelar (evento, ação social, atividade) | ✅ | Participar → tela de confirmação com +moedas; cancelar e participar de novo **não** dá moedas outra vez |
| 12 | Criar publicação (7 tipos) com capa | ✅ | "+" → tipo → formulário → Criar. Capa vai para o bucket `post-covers` |
| 13 | **Editar** publicação | ✅ | ⋮ no detalhe (só autor) → Editar → Salvar |
| 14 | **Excluir** publicação | ✅ | ⋮ → Excluir → some do feed e do perfil |
| 15 | Perfil próprio e de outros, seguir/deixar de seguir | ✅ | Contadores atualizam |
| 16 | **Seguidores / Seguindo** | ✅ | Tocar nos números do perfil |
| 17 | Editar perfil: foto, **capa**, nome, @, bio, pronomes | ✅ | Configurações → Editar perfil. Título e selos ainda vêm do catálogo mock |
| 18 | **Configurações**: alterar senha, termos, privacidade, sair | ✅ | Ícone de engrenagem no perfil ou menu lateral |
| 19 | **Excluir conta** (LGPD) | ✅ | Configurações → Excluir conta → digitar EXCLUIR. Apaga tudo em cascata |
| 20 | **Salvos e interesses** | ✅ | Menu lateral → Salvos |
| 21 | Enviar moedas para o autor / amigo | ✅ | Débito e crédito no ledger; extrato na Carteira |
| 22 | Extrato de moedas na Carteira | ✅ | Mostra bônus, participação e envios |
| 23 | Doação em R$, compra de moedas, loja, inscrição em comunidade | ✅ | Migrados na Entrega 4 (Pix sandbox) |
| 24 | Stories, mensagens, notificações, recompensas, conquistas | ✅ | Migrados nas Entregas 2 e 3 |

**Conta de teste** (só desenvolvimento): definida em `supabase/seed.sql`
(bloco "Conta de teste"). A mesma conta já completou o onboarding e tem uma
participação e um comentário. Para testar o onboarding de novo, crie outra
conta pelo app.

### Validação feita (navegador, contra o Supabase real)
Login → onboarding (@ repetido recusado → @ livre) → CEP 78005-000 preenchido
pelo ViaCEP → feed com o conteúdo de Cuiabá e +100 moedas → participar do
mutirão (+25 moedas, 4 confirmados no banco) → comentar → criar discussão (+30
XP) → editar → excluir → perfil → configurações. Moedas, XP e ledger conferidos
direto no banco.

### Pendências de configuração (painel do Supabase, sem código)
1. **Templates de e-mail com código**: em *Authentication → Email Templates*,
   colocar `{{ .Token }}` nos templates *Confirm signup* e *Reset password*
   (hoje eles só têm o link). O app pede o código de 6 dígitos; o link também
   funciona depois do item 2.
2. **URLs de redirecionamento**: *Authentication → URL Configuration* →
   Site URL `https://vihangel.github.io/saveasy/` e Redirect URLs com
   `http://localhost:8765/**` e `app.saveeasy://login-callback`.
3. **Google e Facebook**: *Authentication → Providers* (client id/secret de
   cada console). No mobile, registrar o deep link `app.saveeasy://` no
   iOS (URL Types) e no Android (intent-filter).
4. **Proteção contra senhas vazadas**: *Authentication → Policies* → ativar
   "Leaked password protection" (advisor de segurança).
5. **Conta de teste**: o repositório é público e a senha dela está no
   `seed.sql`. Excluir essa conta (e as contas demo, `is_demo = true`) antes do
   lançamento ou ao criar o projeto de produção.
6. **SMTP próprio** antes de abrir para o público (o SMTP padrão do Supabase
   tem limite baixo de envios por hora).

### Decisões tomadas nesta entrega (validar)
- `is_username_available` só para usuários logados (o @ é escolhido depois do login).
- Quem pode criar **propaganda**: empresa, influenciador e comunidade (pessoa física não).
- Enviar moedas dá XP de metade do valor (regra herdada do protótipo). Pode
  virar farm entre contas; sugestão: XP só para o primeiro envio do dia por destinatário.
- Feed "Região" usa cidade/UF do perfil (padrão Cuiabá-MT) + tutoriais e eventos online.
- Ordenação "Popular" = curtidas + 2×comentários + 3×participantes + interesses
  (sem decaimento por idade ainda).

### Problemas conhecidos
- Telas ainda no mock (item 23–24) usam o usuário "espelhado" do Supabase:
  moedas gastas lá (resgatar recompensa, comprar pacote) não voltam para o banco.
- Stories mock mostram autores fora de Cuiabá.
- Paginação do feed por offset (30 por página); trocar por cursor quando houver volume.

### Próxima entrega sugerida
Stories, mensagens (Realtime) e notificações no Supabase (fase 4 do roadmap),
seguidos de recompensas/conquistas com catálogo no banco.
