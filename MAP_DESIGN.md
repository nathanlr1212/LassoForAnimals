# Mapa — especificação proposta em studs
Eixos X largura, Y altura, Z distância. Morro ocupa X -160 a 160, Z -240 a 0, topo Y=60; vale Y=0. Estrada única X -80 a 80, Z 20 a 2420, oito segmentos consecutivos de 300 studs. Sem curvas, bifurcações ou teleporte entre biomas. Plataforma na borda Z=-20 a 0, Y=60, largura 200. Câmera voltada +Z. Animais cruzam X de -75 a 75 ou inverso, em faixas Z dentro da região. Decorações fora do corredor de mira, principalmente |X|>80. Limites naturais laterais, céu claro, grama saturada, terra em camadas, pedras, árvores low poly. Morro não pode ser bloco flutuante: base larga, taludes, topo plano, penhasco frontal. Barreiras invisíveis na borda, sem impedir raycast de captura.
## Topo
Corredor central X -25 a 25; três bases à esquerda e três à direita, centros X ±95 e Z -65,-130,-195. Cada base ~110×55, cercas, placa de dono, oito slots em duas fileiras, estação de treino e espaço de expansão. Spawn no corredor traseiro. Lojas em bolsões laterais do corredor, sem bloquear circulação. Placas e caminhos de terra; plataforma compartilhada na frente. Ajustar dimensões se teste revelar sobreposição.
## Regiões iniciais (ordem proposta)
1 Fazenda: grama, feno, celeiro, galinha, porco, ovelha, vaca, cavalo.
2 Deserto: areia, cactos, dunas, lagarto, escorpião, feneco, camelo, cobra.
3 Assombrado: névoa, abóboras, morcego, gato fantasma, corvo, lobo, cavalo espectral.
4 Robótica: neon, engrenagens, rato robô, gato robô, cão robô, aranha mecânica, dragão robô.
5 Selva: cipós, ruínas, tucano, macaco, gorila, pantera, tigre.
6 Sakura: cerejeiras, pontes laterais, carpa, panda, grou, kitsune, dragão oriental.
7 Oceano: corais, água estilizada, caranguejo, polvo, golfinho, tubarão, baleia.
8 Neve: gelo, pinheiros, pinguim, foca, rena, urso polar, mamute.
## Alcance visual
Mapear Range para Z por interpolação linear entre marcos configuráveis. Começar com primeira região acessível; linha vermelha transversal local indica limite. Servidor usa mesma função. Não confundir alcance virtual com distância física. Placas de requisito nas transições. Testar visibilidade dos animais distantes com streaming e zoom. Construir mapa no Studio via script de geração idempotente; não apagar objetos externos à pasta gerada.
