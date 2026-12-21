# Roadmap e critérios de aceite
- [x] 0. Inspecionar ambiente, Blender, Rojo, projeto existente; criar estrutura e README com comandos reais.
- [x] 1. Gerar morro, estrada reta, oito segmentos, seis bases e lojas provisórias. Testar circulação e visão +Z.
- [ ] 2. Gerar cinco animais no Blender, laço inicial e boneco. Exportar, conferir previews e importar; se importação manual, documentar passos e não marcar concluída.
- [x] 3. Spawn e movimento da Fazenda, respawn e hitboxes. Testar 10 animais por pista.
- [x] 4. Câmera, mira, laço, captura autoritativa. Testar acerto, erro, fora da zona e dois jogadores no mesmo alvo.
- [x] 5. RangeToZ, linha vermelha e treinamento. Testar fronteiras e cooldown.
- [x] 6. RNG, dados e revelação. Testar distribuição, pular e recompensa única.
- [x] 7. Inventário, base, renda, favoritos, equipar melhores. Testar slots cheios e venda.
- [x] 8. Lojas, expansão, treino melhorado. Testar saldo insuficiente e compras duplicadas.
- [x] 9. DataStore, migração, ganhos offline. Testar falha de load, reentrada e desligamento.
- [ ] 10. Gerar e importar 35 animais restantes, laços e decoração dos sete biomas; validar visibilidade e desempenho.
- [x] 11. Índice, missões, eventos, recompensas e tutorial.
- [ ] 12. UI final, sons licenciados, mobile/controle, acessibilidade e configurações.
- [ ] 13. Testes multiplayer seis clientes, segurança, desempenho, revisão visual, documentação de publicação.
Ao concluir cada fase: listar arquivos, comandos, testes e resultados reais, pendências e instruções manuais. Não avance sobre falhas críticas. MVP jogável = fases 0–9. Não publicar automaticamente.

## Registro da fase 0

- Lidos os oito Markdown originais. A pasta recebida não tinha fontes, place ou metadados Git. Encontrados Git 2.45.1, Python 3.14.5, Blender 5.3.1 (Steam) e Roblox Studio 0.751.0.7511598. Sem Rojo ou CLI Luau no PATH. Rojo 7.8.1 extraído na pasta local ignorada `.tools/rojo` após conferir o SHA-256 do pacote oficial.
- Criados `.gitignore`, `default.project.json`, [README.md](README.md), as pastas de `src`, `tests/UnitTest/Cases`, `tools` e a estrutura de `assets` prevista em BLENDER_ASSETS.md.
- Executados `git --version`, `python --version`, `blender --version` pelo caminho da instalação e `rojo --version`. Os comandos de build e sourcemap do README geraram o place e a árvore dos serviços. O servidor de `rojo serve` abriu a porta 34872 em loopback, respondeu a uma consulta local e foi encerrado.
- O build funciona sem o plugin. Após testar a fase 1, o plugin local foi instalado com autorização por `rojo plugin install`. No Studio, o Rojo 7.8.1 conectou a `LassoForAnimals` em `localhost:34872`. A primeira gravação foi bloqueada pela permissão de edição de scripts. Em seguida, tanto a alteração de um comentário no disco como a restauração do original foram verificadas em `ServerScriptService.Bootstrap` sem rebuild. A tarefa `.vscode/tasks.json` reinicia o servidor sob demanda.

## Registro da fase 1

O arquivo [LassoForAnimals.rbxl](LassoForAnimals.rbxl) foi salvo localmente com o mapa gerado. O morro tem topo em Y=60, spawn traseiro e mirante voltado a +Z. A única estrada vai de Z=20 a 2420. As oito regiões têm 300 studs cada e guardam limites de travessia lateral de X=−75 a +75. Há seis bases com 48 posições no total, áreas de expansão, apoio para treino e três barracas provisórias.

### Arquivos

- `src/shared/Configs/{Map,Biomes}.luau` e `src/shared/Shared/{Strings,MapQuery}.luau` centralizam medidas, regiões, textos em português e filtro de visão.
- `src/server/{Bootstrap.server,MapGenerator,Hill,Valley,Construction,EnvironmentData}.luau` montam o mapa. `src/client/Arrival.client.luau` orienta a câmera na chegada.
- `tools/{generate_assets,environment_generator}.py`, `assets/manifest.json` e os cinco conjuntos de arquivos em `assets/{blender,exports,previews}/environment`. As duas capturas do Studio estão em `assets/previews/studio`.
- `tests/UnitTest/{RunUnitTest,Cases/MapGenerator_Test}.luau`, `src/server/UnitTestRunner.server.luau` e seu `.meta.json`, `tests/{MapChecks,ClientChecks,Walk}.luau`. Mapeamento e instruções em `default.project.json` e [README.md](README.md).

### Verificação realizada

- Executado `blender -b --factory-startup -t 2 --python-exit-code 1 --python tools/generate_assets.py -- --output assets` pelo caminho do Blender 5.3.1. Os cinco GLBs foram reimportados em cenas limpas. Dimensões, quantidade de malhas e nomes dos materiais conferidos. Prévias inspecionadas. No Studio a montagem usa peças geradas com os dados do Blender, sem upload dos GLBs.
- `rojo build`, `rojo sourcemap --include-non-scripts` e duas execuções de `MapGenerator.generate()` em Edit. Uma única árvore com 1.976 peças. O teste de regeneração preservou o vizinho e recusou um objeto sem marca de autoria.
- Em Play, um cliente. Seis testes unitários passaram. O primeiro teste de circulação identificou postes invadindo a plataforma e placas no corredor. Após reposicioná-los, `MapChecks` validou 11 passagens, quatro barreiras físicas e 216 raios livres. O personagem completou os oito pontos de `Walk` e parou na borda em Z≈−0,49.
- `ClientChecks` confirmou avatar e câmera em +Z e atingiu os oito pisos com streaming ativo. `luau-lsp analyze` com sourcemap e definições Roblox não apontou erros nos 17 arquivos Luau. `python -m py_compile tools/generate_assets.py tools/environment_generator.py` passou.

### Pendências

Para repetir a geração e os testes, siga o [README](README.md). Donos, NPCs, compras e treino ainda não estão ativos. Alvos distantes com zoom, múltiplos clientes e desempenho seguem para suas fases. Nada foi publicado.

## Registro da fase 2 em andamento

- [x] Criados e revisados cinco animais originais da Fazenda, a corda velha e o boneco de madeira. Sete arquivos editáveis novos em `assets/blender`, 15 FBXs e dois GLBs em `assets/exports`, prévias em `assets/previews` e metadados em `assets/manifest.json`.
- [x] Introduzidos `tools/{animal_generator,animal_rig,farm_assets,lasso_generator,preview_poses}.py`. Atualizado `tools/generate_assets.py` com `--set farm` e `--only`. Executado o gerador primeiro com `--only Cow` e depois para o grupo. Executado `tools/preview_poses.py` em segundo plano. Comandos completos e [inspeção visual no README](README.md#animais-laço-e-boneco).
- [x] Verificadas em cenas limpas as três ações de cada animal a 24 fps. Reimportação confirmou oito ossos por rig, pesos rígidos, cores por vértice, duração, movimento e fechamento das poses. Contagens de triângulos — galinha 644, porco 556, ovelha 816, vaca 708 e cavalo 684. Um material por animal. Os GLBs do laço e do boneco mantiveram dimensões e cores por vértice.
- [x] Criados `src/server/FarmLibrary.luau`, os sete módulos gerados pelo Python em `src/server/FarmData` e `tests/UnitTest/Cases/FarmLibrary_Test.luau`. Atualizados bootstrap, morro e catálogo de strings. As prévias no ServerStorage têm articulações, hitboxes, pontos de ancoragem e Animator nos animais. Bonecos posicionados nas seis bases. Atualizado o arquivo local da raiz.
- [x] `rojo build` e `rojo sourcemap` passaram. Conferidos os 24 scripts sincronizados com o Studio em relação ao disco. `luau-lsp analyze` não apontou erros nos 26 fontes Luau e `python -m py_compile` passou nos sete scripts. Em Play com um cliente passaram 10 de 10 testes, mais 11 passagens, quatro barreiras e 216 raios de visão. Teste temporário equipou o laço no avatar e atingiu as cinco hitboxes com raios do mirante. Não houve lançamento nem captura. Os alvos de teste foram descartados ao interromper Play.
- [ ] Validar as malhas animadas dos FBXs e os GLBs no 3D Importer do Roblox Studio. O manifesto mantém `local_parts_only`. As peças nativas recebidas via Rojo são prévias sem os clipes do Blender. Procedimento manual no [README](README.md#conferir-a-importação-local-no-studio), com upload desativado. A fase 2 permanece aberta até essa validação. A fase 3 prevê o primeiro movimento lateral de animais na Fazenda.

## Fase 3

A Fazenda usa dez faixas independentes, travessias laterais, seleção ponderada no servidor e hitboxes consultáveis. `Configs/Animals`, `Shared/Trajectory`, `AnimalSpawnService`, `AnimalVisual`, `Game.client` e bootstrap. O cliente anima as articulações das prévias por interpolação, sem Humanoids.

Em Play, `Trajectory_Test` e a suíte anterior passaram (14/14). A observação de `tests/HerdChecks.luau` no servidor mediu dez simultâneos e dez reposições com direção invertida em 22,4 s. O cliente mostrou os dez modelos. `rojo build` e `rojo sourcemap` passaram. Para repetir, execute HerdChecks no servidor sem capturas. As outras sete regiões aguardam suas próprias espécies.

## Fase 4

Incluídos `Aim`, `CaptureService`, `GameService`, `Profiles`, `LassoController`, `RopeVisual`, `GameContext`, `UI`, strings e `Capture_Test`. A mira exige laço e plataforma. Validação, reserva e concessão no servidor. Duas cópias do Rojo geraram módulos duplicados. Conferidas e removidas apenas 15 cópias idênticas. A conexão local ficou ativa.

Em Play passaram 16 testes. Chamadas reais retornaram Zone, NoTool, Miss, Caught e Wait. O clique direito abriu a mira, segurar e soltar capturou uma galinha e desequipar restaurou a câmera. O teste com dois perfis concorrendo pela mesma reserva concedeu uma vez. Falta repetir com dois clientes independentes na fase 13.

## Fase 5

Implementados `Shared/Range`, `Configs/Training`, `PlotService`, `TrainingService`, `RangeVisual` e `Range_Test`. O servidor designa a base e mede a distância ao boneco. O mesmo cálculo limita a captura e posiciona a linha no cliente. Aproxime-se do alvo da base e use Treinar.

Em Play, 18/18 testes passaram, incluindo os nove marcos, interpolação, extremos e cooldown. Um pedido longe do boneco foi recusado. Um valor adulterado de 900000 foi ignorado, o treino de madeira concedeu +5 e a linha passou de Z=320 para 322,5. Repetir após 0,17 s retornou Wait.

## Fase 6

Adicionados `LuckService`, `AnimalStats`, `Sizes`, `Mutations`, `Lassos`, `Reveal` e `Luck_Test`. O servidor fixa a espécie, limita o produto dos dados a 100, normaliza pesos e calcula a chance conjunta de tamanho e mutação condicionada à rolagem. O crédito ocorre antes de exibir o ViewportFrame.

Em Play, 20/20 testes passaram. Conferidos 10.000 pontos por distribuição com sorte 1 e o teto de sorte. A primeira versão da prévia falhou ao construir a câmera. Corrigida e testada com porco e galinha. Pular e Fechar funcionaram e o inventário continha dois registros após duas capturas. A revelação fecha sozinha após 5,5 s.

## Fase 7

Criados `InventoryService`, `EconomyService`, `InventoryController`, `Navigation`, configuração de economia e `Inventory_Test`. Atualizados `PlotService`, `GameService`, HUD, atalhos e textos. As rotas caminham pelo morro. A mochila padrão interceptava o botão do mirante em telas baixas. Agora o atalho 1 e um botão cuidam do laço.

Em Play passaram 23/23 testes, incluindo lotação, crédito sem repetição e venda atômica. Com um cliente, o botão do mirante iniciou a caminhada. Uma galinha Prata equipada pela interface apareceu no slot 1 com o mesmo identificador, rendeu $2/s e a venda retornou Protected. Aproximado o destino da rota da borda após detectar oclusão na primeira faixa. Build, sourcemap, análise Luau e salvamento local passaram. Para reproduzir, use Animais, Equipar e a estrela. A verificação com seis donos simultâneos fica para a fase 13.

## Fase 8

Gerado o balconista original em Blender com `--set environment --only Vendor` em `tools/generate_assets.py`, com `environment_generator.py`, `EnvironmentData`, manifesto, .blend, GLB e prévia. Reimportados 36 blocos. Criados `ShopService`, `Shared/Offers`, `ShopController` e `Shop_Test`. Atualizados integração, navegação, textos, economia e base. Lojas → Ir até lá → E no balcão. O inventário cresce em 10, começando em $2.000 e dobrando, decisão provisória de balanceamento. As variantes usam a geometria inicial com materiais e cores ajustados até o trabalho de arte da fase 10.

`rojo build`, sourcemap, análise e 26 testes únicos passaram. Uma segunda conexão do Rojo havia criado quatro módulos repetidos. Conferidos por classe e fonte, retirados os excedentes e repetida a suíte. Em Play a distância e o saldo insuficiente bloquearam compras. Quatro vendas renderam $3.360. Comprados palha, base com dez espaços e couro no balcão. Saldo $60. A repetição retornou Owned. Observados +15 de treino, dois dados na captura e dez slots físicos. Após a correção da rota, o avatar chegou em Z≈−1,51 e capturou uma vaca na primeira faixa. Verificados 11 percursos, quatro barreiras e 216 raios.

## Fase 9

Adicionados `DataService` e `Data_Test`. Atualizados `Profiles`, `EconomyService`, `GameService`, `GameContext`, strings e filtro estático de `ClientChecks`. Servidores usam UpdateAsync, migração v1 → v2, trava de 180 s, até quatro tentativas, autosave escalonado, saída e BindToClose. O Studio usa memória isolada. Nenhuma chave real foi acessada.

Em Play, `RunUnitTest` aprovou 35/35. Simuladas falha persistente, migração, dados inválidos, versão nova, expiração, resposta perdida após commit, reentrada imediata, metadados, seis perfis ao fechar e encerramento durante autosave. Uma vaca de $15/s rendeu $108.000 após 48 h com teto de 8 h a 25%, sem novo crédito ao reconectar. Na sessão local o lastSeen avançou 65 s com o autosave. Refeitos `ClientChecks`, `MapChecks` e `Walk` em um cliente, com oito pisos atingidos e parada em Z≈−0,49. Build, sourcemap e análise passaram. A validação com DataStore real e servidores concorrentes exige um ambiente de teste separado e autorizado. Nenhum acesso a API do Studio foi habilitado.

## Fase 10 em validação

- [x] Aprovado pelo usuário o estilo mais quadrado, com cores vivas e detalhes da Fazenda. Preservado o primeiro grupo em `assets/studies/Fazenda/Originais.zip`. O estudo de `tools/farm_study.py` orientou a revisão dos cinco animais. Gerados e inspecionados os outros 35 em `tools/wildlife.py`. [Catálogo dos 40 FBXs em repouso](assets/previews/animals/Catalog.png).
- [x] Gerados sete marcos laterais em `tools/biome_generator.py`, seis novos laços e cinco bonecos em `tools/lasso_generator.py`. O cósmico é um modelo reservado, sem entrada na loja. O projeto usa seis laços e seis níveis de treino. Reimportados no Blender e conferidos os 120 FBXs com ações e os GLBs. Comandos e regeneração no [README](README.md).
- [x] Atualizados `Valley`, `AnimalSpawnService`, `AnimalStats`, `AnimalVisual`, `DistantView`, `RangeVisual`, `LassoController`, configurações, lojas, base e testes. Os marcos ficam fora da pista. O zoom usa uma representação local que reduz a distância de renderização em torno da câmera mantendo a perspectiva. Corrigidos cauda da carpa, referência de região e retorno da câmera. Retiradas seis cópias idênticas do Rojo antes de reativar só o plugin local.
- [x] Build e análise Luau passaram. 38/38 testes em Play, incluindo os 40 rigs, textos e rendas de oito regiões. `HerdChecks` mediu 52 faixas e 52 reposições em 27,94 s. Em `DistantChecks`, 20 cantos com diferença abaixo de 0,001 pixel. Foram vistos pinheiros, corais e animais até a Neve. Em uma sessão do Studio, 150 quadros com zoom a 15° e 51 animais no fim da amostra deram média de 60,15 FPS e percentil 95 de 19,33 ms. É uma amostra local.
- [x] Em alcance 150 o alvo do Deserto retornou TooFar. Com dez treinos e alcance 200, o lagarto da primeira faixa foi capturado e equipado. Em nova sessão, uma venda de $1.800 financiou couro e palha. Conferidos o novo modelo de cada item, dois dados, +15 de alcance e saldo de $500.
- [ ] Os modelos do jogo são as montagens locais exportadas do Blender para Luau. Os FBXs e GLBs ainda precisam da conferência no 3D Importer do Studio, com upload desativado. Fases 2 e 10 permanecem abertas. Falta repetir desempenho e mira com seis clientes e aparelhos móveis.

## Fase 11

Criados `Configs/Events`, `QuestService`, `RewardService`, `Journal` e `Progress_Test`. A tabela de eventos UTC compartilhada governa o relógio do cliente e os bônus do servidor. Atualizados estado, textos, treino e sorte. O índice usa silhuetas ou modelos por espécie. O servidor protege os prêmios por região, três metas diárias e tempo de jogo. Valores e intervalos iniciais no [README](README.md).

Em Play, 42/42 testes passaram, incluindo virada UTC, prêmio de índice único, duração de sessão e janela de bônus. Conferida a página Neve e depois a Fazenda com 2/5 espécies após capturar duas galinhas e um porco. Durante Sorte ×2 o dado 3 resultou em sorte 6. O botão de missão pagou $250, e repetir o pedido retornou AlreadyClaimed. O tutorial chegou a 6 (concluído) após capturar, equipar, receber renda, treinar e comprar palha. Build e análise passaram. O balanceamento ainda precisa ser observado em sessões mais longas.

## Fase 12 em validação

- Atualizados `Preferences.luau`, `LassoController.luau`, a interface, os textos e a validação das preferências no servidor. O som de resposta usa o arquivo integrado do Roblox.
- Executados `rojo build`, `rojo sourcemap`, análise Luau e Play com 42/42 testes aprovados. O simulador de iPhone 17 Pro em paisagem exibiu os comandos. O servidor aceitou as quatro preferências e ignorou a chave indevida cash. O áudio indicou carregamento. Após restaurar a tela padrão, Mirar abriu o retículo ampliado de 52 pixels. A cópia local foi salva.
- Pendentes o gesto de lançamento em tela sensível ao toque, controle físico, revisão de áudio e testes com seis clientes independentes. Os cliques automatizados no simulador móvel não confirmaram a ativação da mira.

### Fase 12 - Studio, versao 7
Integrado AudioFeedback em Preferences no lugar 139939297034445, preservando os ajustes do Studio. Play com 40 modelos, 48 animais ativos, uma base atribuida e RanchFeedback pronto. Evento simulado de treino confirmou velocidade 1.65, volume 0.14 e parada. Salvo no Roblox sem publicar. Pendente identificar origem do aviso de tipo do asset 203785492 no console e validar sons em partida real. A copia local difere do Studio.

### Fase 12 - Audio, versao 10
27 efeitos no cliente com timbres integrados, gestos do laco e abertura de caixa. Build Rojo e compilacao Luau do cliente passaram. Play isolado: 74/74 notas e zero disparos apos silenciar. Treino simulado pelo servidor acionou tres camadas. Gerados 27 WAVs alternativos originais sem upload. Pendente escuta em aparelhos, teste ponta a ponta e origem do aviso de asset 203785492. Ver tests/AudioChecks.md.

### Fase 12 - Studio versao 12
Adicionado suporte a um clipe por evento em AudioFeedback. Rojo e compilacao do cliente passaram. Play isolado sem IDs: 74 notas, zero disparos apos silenciar. Fluxo ElevenLabs com 27 efeitos configurados em SFX v3. Fila gratuita ocupada, sem geracao, upload ou teste de clipes v3.

Fase 12 - ElevenLabs SFX v3 gerou Aim, Zoom, Capture e Bought em assets/audio/ElevenLabsV3 (PCM16 mono 44100 Hz). Outros 23 efeitos sem geracao por fila gratuita ocupada. Importacao e IDs Roblox pendentes.
