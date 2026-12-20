# Blender obrigatório para assets finais
Use Blender instalado localmente e Python bpy. Verifique `blender --version` ou caminho do executável. Se indisponível, entregue geradores completos e instruções, sem afirmar exportação. Comando exemplo: blender -b -t 2 --python tools/generate_assets.py -- --output assets. Não é necessário instalar plugins desconhecidos.
## Estrutura
assets/blender/{animals,lassos,training,environment}; assets/exports/{animals,lassos,training,environment}; tools/generate_assets.py; tools/animal_generator.py; tools/lasso_generator.py; tools/environment_generator.py; assets/manifest.json. Salvar .blend editável por espécie e exportar FBX (rig/animações) ou glTF conforme importador. Manifesto com nome, caminho, escala, materiais, animações, versão e estado de importação.
## Direção artística
Low poly blocky, flat shading, cores sólidas, olhos simples, silhueta reconhecível. Evitar cubo único, realismo, texturas pesadas. Construir corpo, cabeça, membros, orelhas, cauda, focinho e detalhes próprios. Vaca branca com manchas pretas e focinho rosa; porco rosa com focinho circular e cauda; galinha com crista e bico; ovelha com lã em volumes; cavalo com crina. Criar variações por espécie, não apenas recolorir. Meta inicial 200–1500 triângulos por animal, 1–3 materiais, ajustar após testes.
## Pipeline passo a passo
1. Limpar cena de geração isolada; definir unidade e convenção de orientação.
2. Criar primitivas e editar geometria; aplicar transformações; materiais nomeados.
3. Posicionar pés no plano do chão, origem central inferior; conferir escala relativa.
4. Criar rig simples com root, corpo, cabeça e membros; parentear peças rígidas ou pesos conforme modelo.
5. Criar ações Idle, Walk, Capture; ciclos sem salto, caminhada no lugar, 24 fps; testar poses e deformações.
6. Salvar .blend; exportar somente objetos da espécie, sem câmera/luzes; verificar FBX em nova cena.
7. Gerar imagens de prévia para revisão e manifesto. Não declarar qualidade visual sem inspeção.
8. Importar no Roblox Studio pelo 3D Importer; conferir orientação, escala, materiais e rig. Publicação de animações exige conta/permissão; registrar IDs reais após importação.
9. Criar Model com root, hitbox invisível, CaptureAttachment, AnimationController/Animator quando necessário. Colisões desligadas nos animais ativos.
## Laços
Gerar corda enrolada e alça aberta usando curvas com bevel convertido em mesh. Variantes couro, reforçado, ferro, ouro, cristal, cósmico. Handle e pontos de ancoragem configurados no Studio. Animação de corda longa via Beam/Attachments e segmentos locais, não simulação física integral.
## Cenário e treino
Blender: árvores, pedras, cercas, feno, barris, caixas, celeiros, fachadas, cactos, cristais, corais, bonecos. Studio: terreno, estrada, plataformas, colisões, iluminação, montagem, NPCs, UI. Bonecos de madeira, palha, pedra, ferro, ouro, cristal e variantes temáticas. Reutilizar módulos de cenário e materiais. Criar primeiro cinco animais e um laço; aprovar estilo antes de produzir os demais.
