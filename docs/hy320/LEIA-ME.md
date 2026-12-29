# Aura 8.0.1 para HY320 — pacote de instalação

Pacote do fork [`vaminc/AuraTv.8_Mod_Hy3xxx`](https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx) para instalar/atualizar o **Aura 8.0.1** no projetor **HY320 (PGT-HY320, Amlogic T950S, Android 13)** e deixá-lo funcionando como tela inicial, com todas as integrações que o Aura usa.

Base: Aura TV `v8.0.1` (commit `88f414b`, 20/12/2026) de [`cookedzera/aura-tv`](https://github.com/cookedzera/aura-tv), com **um** ajuste de código: a categoria `android.intent.category.HOME.JM` no filtro do `HomeActivity` (ver `patch-homejm.diff`).

## Arquivos do pacote (`instalador-hy320.zip`)

| Arquivo | O que é |
|---|---|
| `Aura-8.0.1-hy320.apk` | APK pronto: Aura 8.0.1 + ajuste `HOME.JM` para o HY320 |
| `instalar-hy320.bat` | Atalho para Windows: pergunta o IP e roda o instalador |
| `instalar-hy320.ps1` | Instalador: ADB por Wi-Fi, instala, define Home, desativa o redirecionador JM, concede permissões e configura protetor de tela |
| `LEIA-ME.md` | Este arquivo |
| `patch-homejm.diff` | Única diferença de código em relação ao `v8.0.1` oficial |
| `SHA256SUMS.txt` | Hashes SHA-256 dos arquivos do pacote |

O APK também pode ser baixado sozinho na página de releases: <https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx/releases>.

---

## 1. O que será usado (ADB e outros acessos)

### ADB (Android Debug Bridge) por Wi-Fi — é a única ferramenta de instalação

- Toda a instalação é feita por **ADB na rede local, TCP porta 5555** (depuração por rede do projetor). Não precisa de root no PC.
- **Atenção:** neste firmware do HY320 o ADB de rede é **sem autenticação** e o shell já vem como `root` (`uid=0`). Qualquer aparelho na mesma rede que alcance a porta 5555 tem controle total do projetor. Use só em rede confiável e **desligue a depuração por rede quando não estiver usando**.
- O instalador mostra na tela cada comando ADB e o resultado de cada um.

### Comandos ADB que o instalador executa

| Comando | Para que serve |
|---|---|
| `adb connect <ip>:5555` | Conecta ao projetor pela rede |
| `adb install -r Aura-8.0.1-hy320.apk` | Instala/atualiza mantendo os dados e ajustes do Aura |
| `cmd package set-home-activity app.aura.home/.HomeActivity` | Define o Aura como tela inicial padrão |
| `pm disable-user --user 0 com.jm.jmlauncher` | Desativa o redirecionador de Home do firmware. O HY320 manda o botão Home com a categoria `HOME.JM`, que só o `com.jm.jmlauncher` declarava; com o JM ativo o Android abre um seletor "JM × Aura". O pacote continua instalado — é só desativado, e é reversível |
| `dumpsys deviceidle whitelist +app.aura.home` | Mantém o Aura ativo depois do standby |
| `dpm set-active-admin --user 0 app.aura.home/.SleepAdmin` | Tenta ativar o admin de sono (Standby / timer de sono) — ver limitação na seção 6 |
| `cmd package compile -m speed -f app.aura.home` | Compilação AOT (deixa a abertura mais rápida) |
| `cmd notification allow_listener app.aura.home/app.aura.home.MediaWatch` | Dá ao Aura acesso às sessões de mídia (Now Playing) |
| `settings put secure screensaver_*` | Define o protetor de tela como Aura Ambient e liga ao dormir/dock |
| `cmd location set-location-enabled true` | Liga a localização (necessária para o Aura listar as redes Wi-Fi próximas) |
| `cmd package resolve-activity ...` + `dumpsys` | Conferência final (versão, Home, HOME.JM, processo em primeiro plano) |
| `input keyevent KEYCODE_HOME` | Volta para o Home no fim |

### Permissões e integrações concedidas pelo ADB

| Permissão / appop | Função no Aura | Como é concedida |
|---|---|---|
| `ACCESS_RESTRICTED_SETTINGS` | Permitir ativar o serviço de acessibilidade (botão Home/teclas) no Android 13+ | `appops set ... allow` |
| `POST_NOTIFICATIONS` | Notificações do Aura | `pm grant` |
| `BLUETOOTH_CONNECT` | Ligar/desligar e listar Bluetooth no Control Center | `pm grant` |
| `WRITE_SETTINGS` | Alternar o Private DNS (Bloqueio de anúncios) e ajustes do sistema | `appops set ... allow` |
| `ACCESS_FINE_LOCATION` (+ `COARSE`) | Lista de redes Wi-Fi no Control Center e cidade para o clima | `pm grant` |
| `RECORD_AUDIO` | Brilho da tela no ritmo da música (Beat glow, opcional) | `pm grant` |
| `GET_USAGE_STATS` / `PACKAGE_USAGE_STATS` | Widget "Hoje" (tempo em apps) e memória no Control Center | `appops` + `pm grant` |
| `READ_TV_LISTINGS` | "Continuar assistindo" (Watch Next do Android TV) | `pm grant` |
| `DUMP` | Nome da rede Wi-Fi conectada e relatório de memória | `pm grant` |
| `READ_LOGS` | Botão Perfil do controle e volume segurado | `pm grant` |
| `WRITE_SECURE_SETTINGS` | Ajustes de configurações do sistema feitos pelo Aura | `pm grant` |
| `REQUEST_INSTALL_PACKAGES` | Instalar atualizações baixadas pelo próprio Aura | `appops set ... allow` |
| `AUTO_START` / `APP_AUTO_START` | Ops específicos de TVs TCL/Xiaomi; **o HY320 não tem** (o instalador mostra `--` e segue) | `appops` (opcional) |

Permissões normais do APK (`INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`, `CHANGE_WIFI_MULTICAST_STATE`, `QUERY_ALL_PACKAGES`, `KILL_BACKGROUND_PROCESSES`, `RECEIVE_BOOT_COMPLETED`, `REQUEST_DELETE_PACKAGES`, `MODIFY_AUDIO_SETTINGS`, `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`) são concedidas na instalação.

### Depois de instalado, o que o Aura usa além do ADB

- **ADB local (porta 5555), pelo próprio Aura:** ler teclas seguradas de volume e o botão Perfil (`getevent`/log) e mandar o projetor para standby quando o admin de sono não está ativo (`adb shell input keyevent 223`). **Neste HY320 o admin de sono não persiste** (ver seção 6), então essas funções dependem da depuração por rede continuar ligada.
- **Internet (HTTPS):** GitHub Releases (atualizações), TMDB / TVmaze / JustWatch (Watch, Dica de hoje à noite, Continue assistindo), Open-Meteo e GeoJS (clima e cidade), Bing / Windows Spotlight / Wikimedia (papéis de parede), fanart.tv (Movies & Anime, só com chave própria), ZenQuotes / DummyJSON (citações), Cloudflare (teste de velocidade), DNS-over-TLS (diagnóstico do bloqueio de anúncios).
- **Rede local:** DLNA ("Play on TV"), Aura Drop (celular → TV), descoberta por multicast.
- Nada além disso é enviado; sem conta e sem analytics (conforme `docs/guide.md#privacy` do projeto).

---

## 2. Requisitos

1. PC Windows na **mesma rede Wi-Fi** do projetor, com **ADB (platform-tools)**. O instalador procura o `adb.exe` nesta ordem: pasta do pacote → `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe` → `PATH`.
2. Projetor ligado, com **Depuração USB / por rede (ADB)** ligada em *Configurações → Opções do desenvolvedor*.
3. IP atual do projetor (*Configurações → Rede e Internet*). Nos exemplos abaixo usamos `192.168.1.50`; troque pelo IP que aparecer no seu projetor (muda por DHCP).

## 3. Como instalar

- **Duplo clique** em `instalar-hy320.bat` e digite o IP (ex.: `192.168.1.50`); ou
- `powershell -ExecutionPolicy Bypass -File .\instalar-hy320.ps1 -Tv 192.168.1.50:5555`
- Opção `-ManterJm`: não desativa o `com.jm.jmlauncher` (o botão Home pode abrir um seletor).

Saída esperada no fim:

```
[6/6] Conferindo...
  versao instalada : versionName=8.0.1
  HOME             -> app.aura.home/.HomeActivity
  HOME.JM          -> app.aura.home/.HomeActivity
  com.jm.jmlauncher desativado : True
  em primeiro plano: app.aura.home/.HomeActivity

Pronto: Aura 8.0.1 (HY320) instalado; Home e HOME.JM resolvem para o Aura.
```

Se existir um Aura instalado com **outra assinatura** (por exemplo o APK oficial do GitHub ou uma build feita com outra chave), o `adb install -r` falha com `INSTALL_FAILED_UPDATE_INCOMPATIBLE`; o instalador explica e para sem alterar nada. Nesse caso é preciso desinstalar antes (`adb uninstall app.aura.home`, perde os ajustes do Aura) ou restaurar um backup.

## 4. O que muda no projetor

| Item | Antes | Depois |
|---|---|---|
| App `app.aura.home` | versão anterior (ou ausente) | **8.0.1 (202)** |
| Tela inicial (Home) | launcher de fábrica (`com.htc.htclauncherhighenglishd08/...BarrelActivity`) | **`app.aura.home/.HomeActivity`** |
| Botão Home do firmware (`HOME.JM`) | `com.jm.jmlauncher` → launcher HTC | **Aura** (direto) |
| `com.jm.jmlauncher` | ativo | **desativado** (instalado; reversível) |
| Protetor de tela | o do sistema | `app.aura.home/.Ambient`, ligado ao dormir e no dock |
| Localização | — | ligada (lista de Wi-Fi) |
| Permissões/integrações | — | as da tabela da seção 1 |
| Apps do usuário e launcher HTC | — | nada é apagado |

## 5. Como desfazer

```powershell
$d = "192.168.1.50:5555"   # troque pelo IP do seu projetor
adb -s $d shell pm enable com.jm.jmlauncher
adb -s $d shell cmd package set-home-activity com.htc.htclauncherhighenglishd08/com.mao.launcher.activity.BarrelActivity
adb -s $d uninstall app.aura.home
```

- Só reativar o JM **não** troca o Home de volta; é preciso rodar o `set-home-activity` do launcher HTC (ou escolher no diálogo do Android).
- Para manter o Aura instalado e só voltar o Home para a HTC, rode apenas as duas primeiras linhas.
- Com o app aberto, *Configurações → Remover Aura* também devolve o Home antes de desinstalar.

## 6. Limitações e observações importantes

1. **Atualização pelo próprio app (Configurações → Atualizações):** o APK oficial do GitHub é assinado com a chave do autor original; este pacote usa outra chave (a mesma das releases deste fork). O Aura baixa o APK oficial, mas o Android recusa instalar por cima por assinatura diferente (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`). Para atualizar mantendo dados e o Home no HY320, use sempre o APK/instalador das releases **deste fork** (`vaminc/AuraTv.8_Mod_Hy3xxx`). O APK oficial puro não tem `HOME.JM` — num HY320 o botão Home não iria para o Aura.
2. **Chave de assinatura:** quem compila o projeto gera a própria `launcher/aura.keystore` (ignorada pelo git). Guarde-a se for publicar atualizações; sem ela não é possível atualizar por cima sem desinstalar.
3. **Admin de sono:** no HY320 o `dpm set-active-admin` responde `Success`, mas o aparelho não guarda o admin (`dumpsys device_policy` fica sem admins). O Aura então usa o link ADB para "Tela desligada"/Standby/timer (`input keyevent 223`). Se a depuração por rede for desligada, essas funções deixam de funcionar (o resto continua).
4. **Base:** código upstream `cookedzera/aura-tv` tag `v8.0.1` (commit `88f414b`, 20/12/2026). A 8.0.1 ainda tem issues abertas relatadas pela comunidade (ex.: #33 a #38 no repositório original).
5. **Segurança:** o ADB de rede do HY320 é sem autenticação e root. Desligue a depuração por rede quando não precisar.
6. **Licença:** o projeto original é MIT © 2026 iravi (`LICENSE-MIT-upstream`); as alterações e a documentação deste fork são GPL-3.0 (`LICENSE`).

## 7. Detalhes técnicos do APK

| Campo | Valor |
|---|---|
| Pacote | `app.aura.home` |
| Versão | `8.0.1` (versionCode `202`) |
| minSdk / targetSdk / compileSdk | 22 / 28 / 35 (compilado com platform `android-35`, build-tools `35.0.0`; o oficial usou 36) |
| Tamanho | 2.329.234 bytes |
| SHA-256 do APK | `9194256da4332e274ae63cd5503353902f58f6938e440958c6efb014e43c6347` |
| Assinatura | `CN=Aura Home` (chave do fork; o certificado do APK está em `SHA256SUMS.txt` da release) |
| Diferença em relação ao `v8.0.1` oficial | só a categoria `android.intent.category.HOME.JM` no filtro HOME do `HomeActivity` (ver `patch-homejm.diff`) |
| Como foi gerado | `git merge --ff-only v8.0.1` + patch `HOME.JM` + `powershell -File repo\tools\build.ps1` |

## 8. Verificação rápida (manual)

```powershell
$d = "192.168.1.50:5555"   # troque pelo IP do seu projetor
adb connect $d
adb -s $d shell dumpsys package app.aura.home | Select-String "versionName|versionCode"      # 8.0.1 / 202
adb -s $d shell cmd package resolve-activity --brief -c android.intent.category.HOME -a android.intent.action.MAIN     # app.aura.home/.HomeActivity
adb -s $d shell cmd package resolve-activity --brief -c android.intent.category.HOME.JM -a android.intent.action.MAIN  # app.aura.home/.HomeActivity
adb -s $d shell pm list packages -d | Select-String jmlauncher                             # package:com.jm.jmlauncher
```

## 9. O que foi verificado no HY320 (28/12/2026)

- `instalar-hy320.ps1` executado do zero: `Success` no install, `set-home-activity` Success, JM `disabled-user`, todos os grants `ok` (exceto os ops `AUTO_START`/`APP_AUTO_START`, que não existem neste firmware).
- Instalado `versionName=8.0.1`, `versionCode=202`; atualização por cima manteve os dados do Aura.
- Log do Android ao apertar Home: `START ... cat=[android.intent.category.HOME.JM] ... cmp=app.aura.home/.HomeActivity`.
- Após reiniciar o projetor: boot caiu no `app.aura.home/.HomeActivity` (HOME.JM), JM continua desativado.
- Permissões conferidas no aparelho: `POST_NOTIFICATIONS`, `ACCESS_FINE_LOCATION`, `BLUETOOTH_CONNECT`, `READ_TV_LISTINGS`, `DUMP`, `READ_LOGS`, `WRITE_SECURE_SETTINGS`, `PACKAGE_USAGE_STATS`, `RECORD_AUDIO` etc. concedidas; appops `ACCESS_RESTRICTED_SETTINGS`, `WRITE_SETTINGS`, `GET_USAGE_STATS`, `REQUEST_INSTALL_PACKAGES` = allow.
- Protetor de tela: `screensaver_components=app.aura.home/.Ambient`, `screensaver_enabled=1`, `activate_on_sleep=1`, `activate_on_dock=1`; `location_mode=3`.
- Recursos vistos funcionando: Home com widgets (clima, relógio, Hoje, Continue assistindo/Watch Next, Episódio novo/TVmaze), cartões de apps, Control Center aberto pelo botão Menu, protetor de tela Ambient; sem erros `AndroidRuntime` no log.
