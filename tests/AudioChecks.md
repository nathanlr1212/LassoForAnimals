# Áudio do cliente • fase 12

## Verificação local

Na raiz da branch, use PowerShell com Rojo 7.8.1 e a CLI Luau.

```powershell
New-Item -ItemType Directory -Force build | Out-Null
.tools\rojo\rojo.exe build default.project.json -o build\LassoForAnimals.rbxl
.tools\rojo\rojo.exe sourcemap default.project.json --include-non-scripts -o build\sourcemap.json
.tools\luau\luau-compile.exe --null src/client/Preferences.luau src/client/AudioFeedback.luau
```

Build, sourcemap e compilação passaram. Um teste temporário em Luau com eventos, relógio e áudio simulados passou para inicialização dupla, ausência de perfil, áudio indisponível, recusas, confirmação, captura ascendente, interrupção pelo mute, reativação e 100 treinos consecutivos. Ao final havia três objetos e nenhuma tarefa pendente. O teste não reproduziu áudio real.

## Play no Studio aberto

O build separado não abriu. Na sessão já aberta com o áudio anterior, passaram os 42 testes do servidor, MapChecks (11 passagens, 4 barreiras, 216 raios), ClientChecks e Walk. O personagem renasceu e a saída de áudio continuou conectada.

O código de AudioFeedback foi executado temporariamente no cliente de Play com BindableEvents e perfil simulados. Com duas chamadas start, foram criados um AudioPlayer, uma saída e um Wire. O evento IsPlaying registrou captura (1,15 e 1,55), ação (1,08) e quatro treinos (1,65). Sem perfil e nas recusas não houve reprodução. Silenciar interrompeu a primeira nota e cancelou a segunda mesmo após reativar. A ação seguinte tocou. O reprodutor permaneceu pronto após renascer.

## Validação integrada pendente

Faltam escuta humana e teste com o Preferences da branch, perfil real, menu, compra e demais resultados do servidor. Abra o build acima no Studio e inicie Play. Execute primeiro ClientChecks, Walk, os 42 testes de servidor e MapChecks conforme a seção de testes do README.

No cliente, execute antes e depois dos testes e após renascer.

```luau
local sound = game:GetService("SoundService")
local players, outputs, wires = 0, 0, 0
for _, obj in sound:GetChildren() do
    if obj.Name == "RanchFeedback" and obj:IsA("AudioPlayer") then
        players += 1
        for _, wire in obj:GetChildren() do
            if wire:IsA("Wire") then
                wires += 1
                assert(wire.SourceInstance == obj and wire.TargetInstance == sound.RanchOutput)
            end
        end
        print("Áudio pronto", obj.IsReady)
    elseif obj.Name == "RanchOutput" and obj:IsA("AudioDeviceOutput") then
        outputs += 1
    end
end
assert(players == 1 and outputs == 1 and wires == 1)
```

- Com áudio pronto e som habilitado, capture um animal. Ouça duas notas ascendentes, separadas por 130 ms.
- Treine repetidamente. Cada sucesso deve produzir um toque de até 90 ms, sem fila. Um novo sucesso interrompe o anterior.
- Faça uma compra válida e confira uma confirmação suave. Tente uma compra sem saldo e confirme silêncio.
- Silencie entre as notas de uma captura. Para facilitar o teste, aumente temporariamente capture.gap para 2 no módulo da cópia de teste antes de Play. Confirme que a atualização do perfil chegou antes da segunda nota. Reative e confira que nenhuma nota antiga retorna. Restaure o intervalo original.
- Repita os três sucessos com som desligado e depois ligado. Reinicie o personagem e repita. Confira que nenhum efeito se repete indevidamente e que a contagem acima permanece estável.

## Efeitos originais em avaliação

Arquivos em assets/audio, mono PCM 16 bits a 44,1 kHz. Capture.wav (600 ms) e Action.wav (220 ms) são cortes com ajuste de nível de duas gerações ElevenLabs Sound Effects v2. Train.wav (160 ms) é provisório, feito do ataque filtrado e desacelerado de Action com ressonância sintetizada. A geração direta de treino não iniciou. Projeto https://elevenlabs.io/app/flows/7GksFBboQQmovAcDPKNS.

Nenhum arquivo foi publicado no Roblox. Antes de publicar, confirmar licença e autorização. Após importar, inserir os IDs numéricos como strings em assets no AudioFeedback. Cada ID configurado acrescenta um AudioPlayer e um Wire, com a mesma saída. O contador acima cobre apenas o som integrado. Com todos os IDs, esperar quatro reprodutores, quatro conexões Wire e uma saída do sistema. Cada arquivo toca uma vez por sucesso, sem as alterações de velocidade ou temporizadores do som integrado. Se um clipe não estiver pronto, o som integrado cobre aquele evento.

Build Rojo aprovado. Testes Luau simulados verificaram o comportamento sem IDs, a troca da reserva para clipes prontos, a interrupção entre eventos e o mute. Validar a mixagem por escuta, inclusive em celular, e repetir o Play após a importação.
