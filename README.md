# Lasso For Animals

Projeto local para Roblox Studio, Luau e Blender. O jogador nasce no morro e olha para uma estrada única no sentido +Z. Há [40 espécies em oito regiões](assets/previews/animals/Catalog.png), captura, dados de sorte, inventário, seis bases, renda, treino e três lojas. A Fazenda tem dez faixas e cada região seguinte tem seis. O [roadmap](ROADMAP.md) registra testes e pendências.

![Morro com seis bases e uma estrada longitudinal](assets/previews/studio/morro.jpg)

## Abrir no Studio

Abra [LassoForAnimals.rbxl](LassoForAnimals.rbxl) no Roblox Studio e pressione **F5**. A cópia da raiz inclui o cenário em Edit e os modelos locais. Os sistemas de jogo começam em Play. A cópia não é atualizada automaticamente pelo build. Para editar, abra a pasta extraída no VS Code com `code .` na raiz.

Em **Explorer → ServerStorage**, confira os animais em `AnimalModels`, a ferramenta em `LassoModels` e o boneco em `TrainingModels`. O jogo entrega a corda velha ao nascer e mantém dez faixas na Fazenda. A imagem abaixo mostra os modelos posicionados para inspeção.

![Cinco modelos nativos em uma sessão de inspeção no Studio](assets/previews/studio/fazenda.jpg)

## Jogar no computador

1. Clique em **Ir ao mirante**. O personagem segue pelo corredor e equipa o laço ao chegar. O botão de equipamento e a tecla **1** também alternam o laço.
2. No mirante, clique em **Mirar** ou use o botão direito. Mova o mouse até as bordas para girar a câmera e use a roda para aproximar. A linha vermelha mostra o alcance do jogador.
3. Aponte para um animal e segure o botão esquerdo. Solte com o retículo verde. O servidor verifica o alvo, a distância, o tempo de recarga, a visibilidade e o espaço. **Pular** só adianta a revelação.
4. Abra **Animais** e clique em **Equipar** ou **Equipar melhores**. Só os animais na base geram renda. Para vender, guarde o animal, retire a estrela se necessário, selecione com **+** e confirme o valor total.
5. Clique em **Ir à base** para caminhar até o treino. Treine perto do seu boneco. A corda inicial dá um dado por captura, e o boneco de madeira dá +5 de alcance por acerto.
6. Abra **Lojas**, escolha o destino e pressione **E** no balcão. O vendedor de laços oferece novas cordas e equipa as adquiridas. O de melhorias vende bonecos e espaço na base ou inventário. O de venda abre a lista de guardados.

Os botões de toque e atalhos de controle são iniciais. A rodada de acessibilidade, telas menores e controle está prevista na fase 12.

## Controles e progresso

No celular, toque em **Mirar**, arraste para apontar e use os botões de zoom e de lançamento. No controle, use L2 para mirar, o analógico direito para apontar, R2 para lançar, L1 e R1 para ajustar o zoom, B para sair e Y para abrir o inventário. As configurações permitem ampliar a mira, reduzir movimento, simplificar gráficos e silenciar os sons.

Complete o tutorial capturando um animal, equipando-o, recebendo renda, treinando e fazendo uma compra. Consulte o índice para resgatar prêmios por região completa. As metas diárias de três capturas, dez treinos e $500 de renda pagam $250, $200 e $300. Há recompensas aos 5, 15 e 30 minutos. A cada 15 minutos, um bônus de cinco minutos alterna entre sorte, treino e mutações. Os valores iniciais ficam em [Events.luau](src/shared/Configs/Events.luau).

## Perfis e testes locais

**Durante Play no Studio os dados ficam em memória e são descartados ao parar o teste.** A sessão não acessa chaves reais e não requer ativar o acesso às APIs. No servidor de uma experiência publicada, `DataService` usa `UpdateAsync` na coleção `LassoForAnimals_Profiles`, chave `u_<UserId>`. Nenhuma publicação é feita pelo projeto.

O formato v2 aceita migração de v1. Dados inconsistentes ou de uma versão futura bloqueiam a entrada. A sessão expira em 180 segundos, com salvamento escalonado e liberação na saída e no desligamento. A renda offline corresponde a 25% do rendimento dos animais equipados, por até oito horas, arredondada para baixo. O crédito e a trava são gravados juntos. O teste em servidores reais depende de um ambiente separado, com autorização do proprietário. Para seis donos simultâneos, defina o limite da experiência em seis jogadores antes da publicação.

## Compilar a partir dos fontes

No PowerShell, a partir desta pasta, use o Rojo 7.8.1. Nesta máquina o executável fica em `.tools\rojo\rojo.exe`. Em outra máquina, instale a [CLI oficial](https://rojo.space/docs/v7/getting-started/installation/) e use `rojo` no lugar desse caminho. As pastas `.tools` e `build` são ignoradas pelo Git.

```powershell
$rojo = '.\.tools\rojo\rojo.exe'
& $rojo --version
New-Item -ItemType Directory -Force -Path build | Out-Null
& $rojo build default.project.json -o build\LassoForAnimals.rbxl
& $rojo sourcemap default.project.json --include-non-scripts -o build\sourcemap.json
```

Abra `build\LassoForAnimals.rbxl` no Studio. Gere uma nova cópia com outro nome se já estiver editando um build. A compilação sobrescreve o arquivo de saída. O build novo abre sem geometria até você iniciar Play ou executar o gerador em Edit.

### Gerar o cenário na Command Bar

Em **Edit**, execute o trecho abaixo na Command Bar. Salve localmente para manter a visualização. Ao iniciar Play, o servidor gera o mapa a partir dos scripts carregados.

```luau
require(game:GetService("ServerScriptService").FarmLibrary).install()
local generator = require(game:GetService("ServerScriptService").MapGenerator)
generator.generate()
local camera = workspace.CurrentCamera
camera.CFrame = CFrame.lookAt(Vector3.new(0, 174, -301), Vector3.new(0, 42, -35))
camera.Focus = CFrame.new(0, 42, -35)
```

O gerador substitui apenas `Workspace.GeneratedMap.LassoWorld` com o atributo de autoria correspondente. Coloque objetos manuais fora desse mundo. Se houver uma instância homônima sem a marca, a geração para antes de removê-la. As bases físicas ficam em `LassoWorld.Plots`. Em Play, a pasta `Workspace.PlayerPlots` associa o identificador de cada dono à sua base.

![Vista do vale na direção +Z](assets/previews/studio/mirante.jpg)

## Sincronizar os scripts no VS Code

Ao salvar um arquivo em `src`, o Rojo envia a alteração para o Studio conectado. O fluxo verificado é do disco para o Studio. Mantenha o código no disco. Para ver uma alteração na geometria, inicie um novo Play ou repita a geração em Edit. Salve o place localmente se quiser guardar uma nova cópia montada.

1. Se o plugin já mostra **LassoForAnimals** e **Disconnect**, a conexão está ativa. Não inicie outro servidor na mesma porta.
2. Após reiniciar o computador, abra esta pasta no VS Code e use **Terminal → Executar Tarefa → Rojo — Iniciar sincronização**. A [tarefa](.vscode/tasks.json) usa o executável local de Windows em `.tools/rojo/rojo.exe`. Como alternativa, use o comando PowerShell abaixo.
3. No arquivo do jogo, em Edit, abra **Plugins → Rojo**. Se estiver desconectado, clique em **Connect** para `localhost:34872`. Confira o nome do projeto e as mudanças. Se a lista incluir remoções inesperadas, cancele. Autorize alterações em scripts apenas para o plugin oficial reconhecido. Basta uma conexão ativa por projeto.

O [plugin oficial](https://rojo.space/docs/v7/getting-started/installation/) foi instalado localmente neste PC por `rojo plugin install`. Se uma instalação do Creator Store também estiver disponível, conecte apenas uma das duas. Não é preciso instalar uma extensão do VS Code para salvar os arquivos.

```powershell
& .\.tools\rojo\rojo.exe serve default.project.json --address 127.0.0.1 --port 34872
```

Para parar a sincronização no Studio, clique em **Disconnect**. Encerre um servidor de terminal com Ctrl+C. O servidor iniciado em segundo plano nesta máquina escuta só em `127.0.0.1`. Para encerrá-lo sem afetar outros projetos, use na raiz do projeto o comando abaixo. Nenhuma tarefa foi agendada para iniciar com o Windows.

```powershell
$exe = (Resolve-Path .\.tools\rojo\rojo.exe).Path
Get-NetTCPConnection -State Listen -LocalAddress 127.0.0.1 -LocalPort 34872 -ErrorAction SilentlyContinue |
    ForEach-Object { Get-Process -Id $_.OwningProcess } |
    Where-Object { $_.Path -eq $exe } |
    Stop-Process
```

Sem plugin, repita o build e reabra o arquivo. O jogo não faz chamadas HTTP em tempo de execução.

## Modelos de cenário

O cenário inclui o carvalho, a cerca, o feno, a barraca, o celeiro, o balconista e sete novos modelos para as margens da estrada. Veja o [manifesto](assets/manifest.json) e as [prévias](assets/previews/environment). O mapa usa as dimensões, transformações e cores exportadas para `src/server/EnvironmentData.luau` para montar peças nativas. Os arquivos GLB foram reimportados no Blender para conferência. Não houve upload para o Roblox.

Para regenerar, execute o Blender em segundo plano. Ajuste o caminho para a sua instalação. O processo sobrescreve os modelos de cenário gerados, suas prévias, o manifesto e o módulo de dados. Guarde cópias de edições manuais antes de rodá-lo.

```powershell
$blender = 'C:\Program Files (x86)\Steam\steamapps\common\Blender\blender.exe'
& $blender --version
& $blender -b --factory-startup -t 2 --python-exit-code 1 --python tools\generate_assets.py -- --output assets
```

Altere a geometria em `tools/environment_generator.py` ou `tools/biome_generator.py` e repita o build após gerar. Para exportar apenas os sete modelos das outras regiões, acrescente `--set biomes` ao comando do Blender. Para o balconista, use `--set environment --only Vendor`. O módulo Luau sempre contém todas as receitas de cenário. A escala é de um stud por unidade. No Blender, +Z é a vertical e −Y é a frente. A montagem do Studio converte para +Y e +Z, respectivamente.

## Animais, laço e boneco

Os 40 animais das oito regiões têm arquivos editáveis em [assets/blender/animals](assets/blender/animals). Cada arquivo contém uma malha com cores por vértice, um rig de oito ossos e três ações a 24 fps. Os FBXs em [assets/exports/animals](assets/exports/animals) contêm uma ação por arquivo. A imagem abaixo mostra poses reimportadas de `Idle`, `Walk` e `Capture`, de cima para baixo.

![Poses dos quinze FBXs reimportados no Blender](assets/previews/animals/Poses.png)

O [laço](assets/previews/lassos/OldRope.png) usa curvas com espessura convertidas em malha. O [boneco](assets/previews/training/WoodDummy.png) tem alvo frontal. Seus GLBs estão em `assets/exports/lassos` e `assets/exports/training`.

Para gerar a fase 2, mantenha a variável `$blender` do comando anterior. O primeiro comando substitui os fontes e exportações dos sete modelos, o manifesto e os módulos de `src/server/FarmData`. Use `--only Cow` ao final da primeira linha para gerar somente a vaca. A segunda linha lê os 15 FBXs.

```powershell
& $blender -b --factory-startup -t 2 --python-exit-code 1 --python tools\generate_assets.py -- --output assets --set farm
& $blender -b --factory-startup -t 2 --python-exit-code 1 --python tools\preview_poses.py
```

### Estudo visual da Fazenda

![Vaca atual à esquerda e alternativa mais quadrada à direita](assets/studies/Fazenda/Comparacao.png)

O estudo [Fazenda](assets/studies/Fazenda/manifest.json) contém um .blend separado, três FBXs e uma receita de geometria. Para refazer a comparação no Blender, use o comando abaixo. A versão da direita foi aprovada e integrada. O gerador do estudo grava uma cópia separada. Os arquivos anteriores estão em [Originais.zip](assets/studies/Fazenda/Originais.zip).

Para regenerar os animais das demais regiões, use `--set wildlife` no comando de geração de assets. Para laços e bonecos, use `--set gear`. O jogo usa montagens locais geradas a partir das receitas do Blender. A conferência das animações FBX no importador do Studio continua pendente.

```powershell
& $blender -b --factory-startup -t 2 --python-exit-code 1 --python tools\farm_study.py
```

### Conferir a importação local no Studio

O estado `local_parts_only` do manifesto identifica os modelos montados via Luau. As prévias têm peças rígidas, articulações e pontos de ancoragem. Os chanfros e as ações dos FBXs ainda dependem da validação pelo [3D Importer](https://create.roblox.com/docs/studio/importer).

1. Abra uma cópia de teste do place. Em **File → Import 3D** ou **Import**, escolha primeiro `assets/exports/animals/Cow_Idle.fbx`. Abra as configurações individuais do arquivo. Desative **Upload to Roblox** e confirme que ele continua desativado antes de importar. Não prossiga se a opção não estiver disponível. Não publique animações.
2. Selecione rig **Custom**, unidade **Studs** e inserção no Workspace. Confira a escala contra `sizeXYZStuds` no [manifesto](assets/manifest.json). A vaca deve ficar com os pés no chão, cabeça voltada para +Z, corpo branco, manchas escuras e focinho rosa. Confira os oito ossos e as cores. Se houver diferença de orientação ou unidade, ajuste na prévia de importação antes de repetir nos demais.
3. No **Animation Editor**, selecione o rig importado e carregue cada FBX da mesma espécie por **Import → From FBX**. Confira o encaixe de `Idle`, o ciclo de `Walk` sem deslocamento e a volta de `Capture` à pose inicial. Não confunda os três arquivos com espécies diferentes. Depois da vaca, repita com Chicken, Pig, Sheep e Horse.
4. Confira `OldRope.glb` e `WoodDummy.glb` sem rig, também com upload desativado. Verifique escala, cores, alça e posição do alvo. Para as versões finais, preserve a raiz, os pontos de ancoragem e a hitbox dos modelos locais. Remova apenas a geometria substituída na cópia de trabalho. Retire os atributos `Generator` e `LocalPreview` da versão final antes de substituir uma prévia no ServerStorage. O instalador respeita modelos sem a marca de geração. Guarde a versão manual separadamente do build Rojo.
5. Registre no manifesto somente resultados de importação efetivamente verificados. Nenhum ID foi reservado. O teste de publicação fica fora deste projeto local.

## Testar no Studio

1. Inicie **Play**. Com o cliente selecionado e antes de mover o avatar, execute o conteúdo de [ClientChecks.luau](tests/ClientChecks.luau) na Command Bar. Ele verifica o spawn, a câmera e os oito pisos com streaming.
2. No cliente, execute [Walk.luau](tests/Walk.luau) sem tocar nos controles. O avatar visita duas bases, cruza o corredor e tenta ultrapassar a borda. Os dois scripts são utilitários manuais e não fazem parte do jogo.
3. Selecione **Server** na mesma sessão e execute os comandos abaixo. O executor automático `UnitTestRunner` vem desativado.

```luau
local storage = game:GetService("ServerStorage")
local totals = require(storage.UnitTest.RunUnitTest)(nil, 5)
assert(totals.run == 42 and totals.failed == 0)
local checked = require(storage.MapChecks)()
print(checked.paths, checked.barriers, checked.rays)
```

O resultado esperado é 42 testes aprovados, 11 passagens, quatro barreiras e 216 raios livres. Se o número de testes for maior, confira se há dois plugins Rojo conectados ou módulos com o mesmo nome.

4. No servidor, execute [HerdChecks.luau](tests/HerdChecks.luau) sem capturar por até 33 segundos. O teste aguarda as 52 reposições e confere as direções.
5. No cliente, ative a mira, ajuste o zoom e execute [DistantChecks.luau](tests/DistantChecks.luau). O teste compara a posição na tela de vinte cantos dos cinco pisos distantes. `DistantView` reduz a escala em torno da câmera para evitar o corte de renderização. As peças transitórias não têm colisão nem participam das consultas do laço. Ao sair da mira, `Workspace.DistantView` deve desaparecer. Os alvos, a pista física e a validação continuam nas coordenadas reais.

Os testes de armazenamento usam um substituto em memória. Seis perfis simulados verificam o encerramento. O teste com seis clientes em rede e os testes das malhas importadas ainda estão pendentes.

## Estrutura

| Pasta | Destino |
| --- | --- |
| `src/shared/{Configs,Shared}` | Configurações e módulos no ReplicatedStorage |
| `src/server` | ServerScriptService |
| `src/client` | StarterPlayerScripts |
| `src/gui` | StarterGui |
| `tests/UnitTest` | ServerStorage.UnitTest |
| `tests/MapChecks.luau` | ServerStorage.MapChecks |
| `assets/{blender,exports}` | Fontes e exportações de animais, laços, treino e ambiente |
| `tools` | Geração e verificação local |

O projeto reserva `Remotes`, os quatro contêineres de modelos em ServerStorage e `GeneratedMap`, `ActiveAnimals` e `PlayerPlots` em Workspace. Mantenha os scripts no repositório e salve edições manuais em uma cópia separada. Não há publicação automática.
