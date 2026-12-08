# Turn Off Sensors V2

Modulo para alternar o estado global "Sensors off" pelo botao de Acao do KernelSU ou Magisk.

ZIP pronto para flash neste repositorio: `TurnOffSensorsV2.zip`.

## Como funciona

Diferente da versao antiga, este modulo nao usa um arquivo de estado em `/data/local/tmp`. Ele consulta o proprio servico `sensor_privacy` para saber se os sensores estao desligados e depois chama a transacao de toggle.

Codigos usados, confirmados na AIDL `ISensorPrivacyManager` do AOSP:

| Android | setSensorPrivacy | isSensorPrivacyEnabled |
|---|---|---|
| 10 e 11 | 4 | 3 |
| 12 | 8 | 6 |
| 13 a 16 | 9 | 6 |

## Uso

1. Instale o ZIP pelo KernelSU ou Magisk.
2. Reinicie.
3. Abra o modulo e toque no botao de Acao.
4. O resultado aparece no toast/log: `Sensors off ATIVADO` ou `Sensors off DESATIVADO`.

## Aviso

Com os sensores desligados, camera, microfone e outros sensores param de funcionar para todos os apps. Requer root. Use por sua conta e risco.

## Desinstalacao

Remova o modulo pelo gerenciador. O modulo nao cria arquivos fora de `/data/adb/modules/TurnOffSensorsV2`.
