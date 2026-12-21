# Audio da fase 12

O cliente usa AudioFeedback com 27 sequencias e quatro timbres integrados ao Roblox. Os dez AudioPlayers compartilham um AudioDeviceOutput. A tabela score define inicio, velocidade, volume e duracao de cada nota. O servidor continua decidindo os resultados das acoes. O cliente apenas sonoriza esses resultados e gestos locais.

## Repetir a verificacao

1. Compile com .tools/rojo/rojo.exe build -o build/AudioRevamp.rbxl e use Play no Studio.
2. Verifique RanchOutput e os dez Ranch_* no SoundService do cliente. IsReady deve ficar verdadeiro. O atributo Voice de cada player conta os disparos.
3. Teste menu, pagina, zoom, giro, lancamento com e sem alvo, captura, abertura da caixa e treino. Compare uma raridade 4 ou 5 com uma comum. Teste favoritos, venda, compra, recompensa e recusas.
4. Durante uma sequencia silencie o jogo. Confira que Voice parou de aumentar e que reativar o audio nao repete a sequencia anterior.
5. Verifique o equilibrio em celular e com fones antes de fechar a fase.

## Amostras alternativas

python tools/render_audio.py (numpy) sintetiza 27 WAVs mono PCM16, 44100 Hz em assets/audio/Ranch. Usam a mesma partitura com instrumentos sintetizados diferentes dos timbres do Studio. Nao foram enviados ao Roblox nem vinculados ao jogo. Os tres WAVs antigos na pasta superior foram preservados.

Na versao 10 o teste isolado em Play registrou 74 notas em 27 efeitos e zero disparos adicionais apos silenciar. O evento de treino simulado no servidor acionou tres camadas. Isso nao cobre todos os gestos reais.

## ElevenLabs SFX v3
Fluxo https://elevenlabs.io/app/flows/kqI2hXWtPQnkDDqPhY0q com 27 eventos no modelo eleven_text_to_sound_v3. Geracao pendente. Os WAVs Ranch sao sintetizados localmente. Apos gerar e importar com permissao, configurar atributos de texto SFX_<evento> no ModuleScript AudioFeedback, por exemplo SFX_Tap e SFX_Cast, contendo apenas o ID numerico Roblox. Reiniciar Play e conferir Ranch_Tap e Ranch_Cast. Sem ID ou antes de IsReady, a partitura continua ativa.
