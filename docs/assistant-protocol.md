# Assistant bridge (Android Auto app)

The TiggoOS Android Auto app can act as a **screen + agent** of a self-hosted voice assistant ("brain")
running on the owner's own computer. The brain does the reasoning; the car app listens, shows, speaks and
answers car-data requests. Nothing goes to a cloud service run by this project.

## Pairing
- Link opened on the phone: `tiggoos://pair-assistant?name=<label>&url=ws://<private-ip>:<port>/<path>&key=<secret>`.
- The phone asks for confirmation before saving. Only private addresses are accepted
  (10/8, 172.16/12, 192.168/16, 100.64/10 for Tailscale). The key is kept in app-private storage (no backup).
- From a computer: `adb shell am start -a android.intent.action.VIEW -d '<link>' org.tiggoos.auto`
  (do not paste the key into shared logs).

## Protocol v1 (JSON over one WebSocket, `?chave=<key>`)
Field names are Portuguese because the first compatible brain uses them.

| Direction | Message | Meaning |
| --- | --- | --- |
| car -> brain | `{type:'ola', nome, tipo:'carro', agente:['carro']}` | introduce the screen and what it can execute |
| brain -> car | `{type:'ola', id, versao}` | session id used to match replies |
| car -> brain | `{type:'texto', texto}` | what the driver said |
| brain -> car | `{type:'resposta', say, label, items[], origem}` | reply; the car speaks it only if `origem` is its id |
| brain -> car | `{type:'agente-pedido', id, intencao:{kind:'carro', dado}}` | car-data request, answer within 10 s |
| car -> brain | `{type:'agente-resposta', id, say, label, items[]}` | answer built from Android Auto car data |
| car -> brain | `{type:'rpc', id, metodo:'cartoes'}` | ask for info cards; reply `{type:'rpc', id, ok, valor}` |
| brain -> car | `{type:'cartoes-mudou'}` | cards changed, fetch again |

`dado` is one of `status`, `velocidade`, `combustivel`, `km`, `marcha`. Values the head unit does not expose are
answered as unavailable, never estimated.

## Limits (v1)
- Voice input uses the phone microphone and speech recognizer. The car microphone (`CarAudioRecord`) needs
  car API level 5+; the Tiggo 5X Pro value is UNKNOWN (check the About screen).
- Away from home the brain is reachable only through a private overlay such as Tailscale on both ends.
- Gear is not exposed by the Android Auto app API (the head unit sends it to Android Auto itself, see
  research/drivers/vehicle-bus.md).

## Car notifications
The app keeps the last fuel/range/odometer reading and posts it as a phone notification when fuel turns low and
when the Android Auto session ends. Smartwatches that mirror phone notifications show it too (enable TiggoOS in
the watch app). Resend on demand: `adb shell am start -a android.intent.action.VIEW -d tiggoos://notify/fuel org.tiggoos.auto`
or the button on the phone screen. To keep the UI and voice in Portuguese on a phone set to another language:
`adb shell cmd locale set-app-locales org.tiggoos.auto --locales pt-BR`.
