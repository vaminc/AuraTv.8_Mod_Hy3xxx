<a name="top"></a>
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/remote/media/night.webp">
    <img src="docs/remote/media/dawn.webp" width="100%" alt="Aura — seus apps, com vista.">
  </picture>
</p>

<h1 align="center">Aura TV para HY320</h1>

<p align="center">
  <strong>Fork do <a href="https://github.com/cookedzera/aura-tv">Aura TV 8.0.1</a> para o projetor HY320 (Amlogic T950S, Android 13): botão Home funcionando, instalador por ADB e documentação em português.</strong><br>
  Uma tela inicial calma e rápida para Android TV — sem anúncios e sem conta.
</p>

<p align="center">
  <a href="https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx/releases/latest"><img height="22" alt="Última release" src="https://img.shields.io/github/v/release/vaminc/AuraTv.8_Mod_Hy3xxx?label=release&amp;style=flat&amp;color=c3dbfa&amp;labelColor=142d41"></a>&ensp;<a href="LICENSE"><img height="22" alt="Licença GPL-3.0" src="https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-9de7da?style=flat&amp;labelColor=142d41"></a>&ensp;<a href="https://github.com/cookedzera/aura-tv/releases/tag/v8.0.1"><img height="22" alt="Base Aura 8.0.1" src="https://img.shields.io/badge/base-Aura%208.0.1-ffca85?style=flat&amp;labelColor=142d41"></a>&ensp;<a href="docs/hy320/LEIA-ME.md"><img height="22" alt="Guia de instalação" src="https://img.shields.io/badge/guia-instala%C3%A7%C3%A3o-9a7fd6?style=flat&amp;labelColor=142d41"></a>
</p>

<p align="center">
  <a href="https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx/releases/latest"><img width="152" src="docs/remote/media/get.webp" alt="Baixar o APK do HY320"></a>&ensp;<a href="#instalar"><img width="152" src="docs/remote/media/setup.webp" alt="Instalar no HY320"></a><br>
  <sub>Android 5.1+ · foco no HY320 (Android 13) · <a href="#apresentacao">Apresentação</a> · <a href="#instalar">Instalar</a> · <a href="#adb">ADB e acessos</a> · <a href="#licenca">Licença</a></sub>
</p>

> **Fork não oficial.** O Aura TV foi criado por [iravi / cookedzera](https://github.com/cookedzera/aura-tv) (MIT). Este repositório pega o código oficial **v8.0.1** e acrescenta o que o HY320 precisa para usar o Aura como tela inicial de verdade. O README original está preservado em [README-upstream.md](README-upstream.md).

---

<a name="mudancas"></a>

## O que este fork muda

| Mudança | Por quê |
|---|---|
| Categoria `android.intent.category.HOME.JM` no filtro HOME do `HomeActivity` (`launcher/src/main/AndroidManifest.xml`) | O firmware do HY320 (Amlogic T950S / Droidlogic) não manda o botão Home como `HOME`: manda `HOME.JM`, que só o `com.jm.jmlauncher` declarava — e esse app redireciona para o launcher da HTC. Sem essa categoria, apertar Home nunca abria o Aura |
| Instalador `tools/hy320/instalar-hy320.ps1` (+ `.bat`) | Faz tudo por ADB por Wi-Fi em um passo: instala/atualiza, define o Home, desativa o redirecionador `com.jm.jmlauncher` (reversível) e concede as permissões que cada função do Aura usa |
| Guia completo em português: [docs/hy320/LEIA-ME.md](docs/hy320/LEIA-ME.md) | Lista **o que é usado (ADB e outros acessos)**, cada comando, cada permissão, o que muda no projetor, como desfazer e as limitações |
| Licença **GPL-3.0** para o fork e a documentação, mantendo o aviso MIT original em [LICENSE-MIT-upstream](LICENSE-MIT-upstream) | O código original é MIT © 2026 iravi; as alterações deste fork ficam sob GPL-3.0 |
| Release própria com APK pronto e `instalador-hy320.zip` | O APK oficial não tem `HOME.JM` e é assinado com outra chave; o APK deste fork é assinado com a chave do fork e atualiza por cima das versões anteriores dele |

O código do Aura (fora a linha do manifesto) **não foi alterado**: todos os recursos da versão 8.0.1 continuam iguais aos oficiais.

---

<a name="apresentacao"></a>

## Apresentação

**Aura 8.0.1 em imagens** (tour oficial do projeto original):

| | |
|---|---|
| <img src="docs/remote/media/gallery.webp" width="100%" alt="Galeria de widgets"><br><sub><b>Galeria de widgets:</b> veja como cada widget fica antes de adicionar.</sub> | <img src="docs/remote/media/grid-news.webp" width="100%" alt="Notícia regional no grid de apps"><br><sub><b>News:</b> manchete da sua região na Home e na tela de bloqueio.</sub> |
| <img src="docs/remote/media/playback.webp" width="100%" alt="Controles rápidos durante o filme"><br><sub><b>Quick controls:</b> Menu durante o filme — som, velocidade, timer, próximo episódio.</sub> | <img src="docs/remote/media/controls.webp" width="100%" alt="Control Center expandido"><br><sub><b>Control Center:</b> Wi‑Fi, Bluetooth, entradas, som e luz.</sub> |
| <img src="docs/remote/media/dock.webp" width="100%" alt="Layout dock tvOS"><br><sub><b>Dois estilos:</b> grade Aura com widgets ou dock tvOS.</sub> | <img src="docs/remote/media/original.webp" width="100%" alt="Estilo Original dos apps"><br><sub><b>Estilos de app:</b> Glass, Aurora ou as cores originais de cada app.</sub> |
| <img src="docs/remote/media/style.webp" width="100%" alt="Escolha entre Glass, Aurora e Original"><br><sub><b>Personalização:</b> escolha o estilo na primeira configuração ou depois nas Configurações.</sub> | <img src="docs/remote/media/layout.webp" width="100%" alt="Grade Aura com widgets acima dos apps"><br><sub><b>Home:</b> widgets, apps favoritos, Todos os apps, Filmes e séries e Música.</sub> |

<p align="center">
  <a href="docs/remote/media/aura-8.0.1.mp4?raw=true"><strong>▶ Tour oficial de 33 segundos (MP4, 1080p)</strong></a> · <a href="docs/remote/media/first-run.mp4?raw=true">Primeira execução</a> · <a href="docs/remote/README.md">Todas as imagens e vídeos</a>
</p>

### O que vem na base 8.0.1

- **Protetor de tela:** Cima troca a cena, Esquerda/Direita adiantam; papéis de parede **Movies & Anime**; **Quick Hub**; **Pure Black** para OLED.
- **Quick controls** durante filmes e séries; **News** na Home e na tela de bloqueio; **galeria de widgets**; **Meus programas (My Shows)**; estilos de app.
- **Setup que pode esperar** ("Depois"), lista de **Wi‑Fi** mais completa, login **WPA2/WPA3‑Enterprise**.
- Idiomas: português, inglês, espanhol, alemão, **francês, italiano, hindi, tailandês** e **turco**.
- Mais de 100 correções desde a 7.8 (memória, travamentos, volume segurado, layout em 280/320 dpi, Fire TV etc.). Notas completas: [release 8.0.1](https://github.com/cookedzera/aura-tv/releases/tag/v8.0.1) e [release 8.0](https://github.com/cookedzera/aura-tv/releases/tag/v8.0).

---

<a name="baixar"></a>

## Baixar

Na página de **releases** deste repositório: <https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx/releases/latest>

| Arquivo | Para quê |
|---|---|
| `instalador-hy320.zip` | **Recomendado.** Contém o APK, o instalador (`instalar-hy320.bat` / `.ps1`), este guia em `LEIA-ME.md`, o patch e os hashes |
| `Aura-8.0.1-hy320.apk` | O APK sozinho, para instalar manualmente (ADB ou gerenciador de arquivos do projetor) |

- Pacote: `app.aura.home` · Versão: **8.0.1** (versionCode `202`) · Tamanho: 2.329.234 bytes
- SHA-256 do APK: `9194256da4332e274ae63cd5503353902f58f6938e440958c6efb014e43c6347`
- Base: Aura TV `v8.0.1` (commit `88f414b`) + patch [`HOME.JM`](docs/hy320/patch-homejm.diff) · Licença: GPL-3.0 (fork) / MIT (upstream)

---

<a name="instalar"></a>

## Instalar no HY320

### O que você precisa

1. Um PC Windows na **mesma rede Wi‑Fi** do projetor, com **ADB (Android SDK Platform-Tools)**: <https://developer.android.com/tools/releases/platform-tools>. O instalador procura o `adb.exe` na pasta do pacote, em `%LOCALAPPDATA%\Android\Sdk\platform-tools\` ou no `PATH`.
2. No projetor: **Configurações → Opções do desenvolvedor → Depuração USB / por rede (ADB)** ligada.
3. O **IP atual do projetor** (Configurações → Rede e Internet). Nos exemplos usamos `192.168.1.50`; o seu será outro (muda por DHCP).

### Jeito automático (recomendado)

1. Baixe `instalador-hy320.zip` da [última release](https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx/releases/latest) e extraia.
2. Clique duas vezes em **`instalar-hy320.bat`** e digite o IP do projetor.
3. O instalador instala, define o Aura como Home, desativa o redirecionador JM, concede as permissões e confere o resultado no fim.

Ou, pelo PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\instalar-hy320.ps1 -Tv 192.168.1.50:5555
```

### Jeito manual (só ADB)

```powershell
$d  = "192.168.1.50:5555"                 # IP do seu projetor
$pk = "app.aura.home"

adb connect $d
adb -s $d install -r Aura-8.0.1-hy320.apk
adb -s $d shell cmd package set-home-activity "$pk/.HomeActivity"
adb -s $d shell pm disable-user --user 0 com.jm.jmlauncher

# Permissões e integrações (cada uma habilita uma função do Aura)
adb -s $d shell appops set $pk ACCESS_RESTRICTED_SETTINGS allow
adb -s $d shell pm grant $pk android.permission.POST_NOTIFICATIONS
adb -s $d shell pm grant $pk android.permission.BLUETOOTH_CONNECT
adb -s $d shell appops set $pk WRITE_SETTINGS allow
adb -s $d shell pm grant $pk android.permission.ACCESS_FINE_LOCATION
adb -s $d shell pm grant $pk android.permission.RECORD_AUDIO
adb -s $d shell dumpsys deviceidle whitelist +$pk
adb -s $d shell dpm set-active-admin --user 0 "$pk/.SleepAdmin"
adb -s $d shell appops set $pk GET_USAGE_STATS allow
adb -s $d shell cmd package compile -m speed -f $pk
adb -s $d shell cmd notification allow_listener "$pk/$pk.MediaWatch"
adb -s $d shell pm grant $pk android.permission.READ_TV_LISTINGS
adb -s $d shell pm grant $pk android.permission.DUMP
adb -s $d shell pm grant $pk android.permission.READ_LOGS
adb -s $d shell pm grant $pk android.permission.PACKAGE_USAGE_STATS
adb -s $d shell pm grant $pk android.permission.WRITE_SECURE_SETTINGS
adb -s $d shell appops set $pk REQUEST_INSTALL_PACKAGES allow

# Protetor de tela do Aura + localização (lista de redes Wi‑Fi)
adb -s $d shell settings put secure screensaver_components "$pk/.Ambient"
adb -s $d shell settings put secure screensaver_enabled 1
adb -s $d shell settings put secure screensaver_activate_on_sleep 1
adb -s $d shell settings put secure screensaver_activate_on_dock 1
adb -s $d shell cmd location set-location-enabled true
adb -s $d shell input keyevent KEYCODE_HOME
```

### Conferir se deu certo

```powershell
adb -s $d shell dumpsys package app.aura.home | Select-String "versionName|versionCode"
#   versionName=8.0.1 / versionCode=202
adb -s $d shell cmd package resolve-activity --brief -c android.intent.category.HOME -a android.intent.action.MAIN
#   app.aura.home/.HomeActivity
adb -s $d shell cmd package resolve-activity --brief -c android.intent.category.HOME.JM -a android.intent.action.MAIN
#   app.aura.home/.HomeActivity
adb -s $d shell pm list packages -d | Select-String jmlauncher
#   package:com.jm.jmlauncher
```

Teste no controle: abra qualquer app (ex.: Configurações) e aperte **Home** — deve voltar para o Aura.

Guia completo (tabelas de comandos, permissões, como desfazer, limitações): **[docs/hy320/LEIA-ME.md](docs/hy320/LEIA-ME.md)**.

---

<a name="adb"></a>

## O que é usado: ADB e outros acessos

> **Aviso de segurança:** no firmware do HY320 o ADB de rede (porta **5555**) é **sem autenticação** e o shell já vem como `root`. Qualquer aparelho na mesma rede que alcance essa porta controla o projetor. Use apenas em rede confiável e **desligue a depuração por rede quando não estiver usando**.

### Durante a instalação

| Recurso | Como é usado |
|---|---|
| **ADB por Wi‑Fi (TCP 5555)** | Única ferramenta de instalação; não precisa de root no PC. O instalador imprime cada comando e o resultado |
| `adb install -r` | Instala/atualiza o `app.aura.home` mantendo dados e ajustes |
| `cmd package set-home-activity` | Torna o Aura a tela inicial padrão |
| `pm disable-user --user 0 com.jm.jmlauncher` | Desativa (sem apagar) o redirecionador de Home do firmware; reversível com `pm enable` |
| `appops` / `pm grant` | Concede as permissões que cada integração do Aura usa (tabela abaixo) |
| `settings put secure screensaver_*` + `cmd location` | Protetor de tela do Aura e lista de redes Wi‑Fi |
| `dumpsys deviceidle whitelist` | Mantém o Aura ativo depois do standby |

### Permissões e o que cada uma habilita

| Permissão / appop | Função no Aura |
|---|---|
| `ACCESS_RESTRICTED_SETTINGS` | Ativar serviços de acessibilidade no Android 13+ (botão Home/teclas) |
| `POST_NOTIFICATIONS` | Notificações do Aura |
| `BLUETOOTH_CONNECT` | Bluetooth no Control Center |
| `WRITE_SETTINGS` | Bloqueio de anúncios (Private DNS) e ajustes do sistema |
| `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` | Lista de redes Wi‑Fi e cidade do clima |
| `RECORD_AUDIO` | Brilho no ritmo da música (opcional) |
| `GET_USAGE_STATS` / `PACKAGE_USAGE_STATS` | Widget "Hoje" e memória no Control Center |
| `READ_TV_LISTINGS` | "Continuar assistindo" (Watch Next) |
| `DUMP` / `READ_LOGS` | Nome da rede Wi‑Fi, relatório de memória, botão Perfil e volume segurado |
| `WRITE_SECURE_SETTINGS` | Ajustes de configurações do sistema feitos pelo Aura |
| `REQUEST_INSTALL_PACKAGES` | Atualizações baixadas pelo próprio Aura |
| `dpm set-active-admin .SleepAdmin` | Standby / timer de sono (ver limitações) |

### Depois de instalado, o Aura usa

- **ADB local (porta 5555):** volume segurado e botão Perfil (`getevent`/log) e "Tela desligada"/Standby/timer via `input keyevent 223` quando o admin de sono não está ativo. **No HY320 o admin de sono não persiste**, então essas funções dependem da depuração por rede continuar ligada.
- **Internet (HTTPS):** GitHub Releases (atualizações), TMDB / TVmaze / JustWatch (Watch, Dica de hoje à noite, Continue assistindo), Open‑Meteo e GeoJS (clima e cidade), Bing / Windows Spotlight / Wikimedia (papéis de parede), fanart.tv (Movies & Anime, só com chave própria), ZenQuotes / DummyJSON (citações), Cloudflare (teste de velocidade) e DNS‑over‑TLS (diagnóstico do bloqueio de anúncios).
- **Rede local:** DLNA ("Play on TV"), Aura Drop (celular → TV) e descoberta por multicast.
- **Nada disso é obrigatório para o Aura abrir:** sem internet ele continua funcionando com o que está no projetor. Sem conta, sem analytics. Detalhes em [docs/guide.md#privacy](docs/guide.md#privacy).

---

<a name="muda"></a>

## O que muda no projetor e como desfazer

| Item | Antes | Depois |
|---|---|---|
| `app.aura.home` | versão anterior (ou ausente) | **8.0.1 (202)** |
| Tela inicial | launcher da HTC (`com.htc.htclauncherhighenglishd08`) | **Aura** (`app.aura.home/.HomeActivity`) |
| Botão Home (`HOME.JM`) | `com.jm.jmlauncher` → launcher da HTC | **Aura** (direto) |
| `com.jm.jmlauncher` | ativo | **desativado** (instalado; reversível) |
| Protetor de tela | o do sistema | Aura Ambient (ao dormir e no dock) |
| Apps e launcher original | — | nada é apagado |

```powershell
# Desfazer (troque pelo IP do seu projetor)
$d = "192.168.1.50:5555"
adb -s $d shell pm enable com.jm.jmlauncher
adb -s $d shell cmd package set-home-activity com.htc.htclauncherhighenglishd08/com.mao.launcher.activity.BarrelActivity
adb -s $d uninstall app.aura.home
```

Só reativar o JM não troca o Home de volta: é preciso rodar também o `set-home-activity` do launcher da HTC. Para manter o Aura e só devolver o Home à HTC, rode as duas primeiras linhas.

---

<a name="limitacoes"></a>

## Limitações conhecidas

- **Atualização pelo botão dentro do app:** *Configurações → Atualizações* baixa o APK oficial do GitHub, assinado com a chave do autor original — o Android recusa instalar por cima deste APK por assinatura diferente (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`). Atualize sempre pelas releases **deste fork**. O APK oficial puro também não tem `HOME.JM`, então o botão Home não iria para o Aura no HY320.
- **Chave de assinatura:** cada build gera sua própria `launcher/aura.keystore` (ignorada pelo git). Guarde-a para conseguir atualizar por cima; sem ela, só desinstalando (perde os ajustes do Aura).
- **Admin de sono:** o `dpm set-active-admin` responde `Success`, mas o HY320 não guarda o admin; o Aura usa o link ADB para standby/timer — mantenha a depuração por rede ligada se quiser essas funções.
- **Bugs da base 8.0.1:** o upstream ainda tem issues abertas (ex.: #33–#38 no repositório original) — este fork não altera o código do app.
- **Outras TVs:** o APK também instala em outras Android TV (o `HOME.JM` é só mais uma categoria no filtro HOME, inofensiva), mas o pacote e o instalador foram feitos e testados para o HY320.

---

<a name="compilar"></a>

## Compilar do código-fonte

Requisitos: JDK 11+ (ou o JBR do Android Studio), Android SDK com `platforms/android-35` (ou mais nova) e `build-tools` 34+. Sem Gradle:

```powershell
git clone https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx.git
cd aura-tv
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1
# gera .\launcher\Aura.apk (8.0.1, versionCode 202), assinado com .\launcher\aura.keystore (criada no primeiro build)
```

- Para sair daqui com o mesmo pacote da release: renomeie o APK para `Aura-8.0.1-hy320.apk` e use junto de `tools/hy320/instalar-hy320.ps1`.
- Chaves opcionais de API (TMDB/fanart.tv) e detalhes de build: comentários em `tools/build.ps1` e [docs/guide.md](docs/guide.md#build).
- O patch deste fork é só a linha `HOME.JM` em `launcher/src/main/AndroidManifest.xml`; o diff exato contra o `v8.0.1` oficial está em [docs/hy320/patch-homejm.diff](docs/hy320/patch-homejm.diff).

---

<a name="privacidade"></a>

## Privacidade e dados neste repositório

- **Nenhum dado de aparelho**: este repositório não contém número de série, MAC, IP, nome de rede Wi‑Fi, `android_id`, dumps, backups, listas de apps instalados nem capturas pessoais. Os IPs nos exemplos (`192.168.1.50`) são genéricos.
- **Nenhuma captura de tela foi gerada por este fork:** todas as imagens da apresentação são do tour oficial do Aura (upstream) e pertencem aos seus autores.
- O Aura não tem conta nem analytics; o que ele acessa na rede está listado em [docs/guide.md#privacy](docs/guide.md#privacy).

---

<a name="licenca"></a>

## Licença e créditos

- **Alterações e documentação deste fork:** © 2026 vaminc — **GNU General Public License v3.0** ([LICENSE](LICENSE)).
- **Aura TV original:** © 2026 iravi — **MIT** ([LICENSE-MIT-upstream](LICENSE-MIT-upstream)). O Aura TV é um projeto independente de [cookedzera](https://github.com/cookedzera/aura-tv); este fork não é afiliado nem endossado pelo autor original.
- **Fotografias, vídeos, fontes e marcas** mantêm suas próprias licenças (ver [docs/guide.md#credits](docs/guide.md#credits)): fotos do Windows Spotlight/Bing/Wikimedia, citações de ZenQuotes/DummyJSON, dados de filmes/séries do TMDB/TVmaze/JustWatch, clima do Open‑Meteo, fonte Inter (SIL OFL), entre outros.
- Obrigado aos contribuidores do upstream citados nas releases (ahmed-h-ayyad, mtpix789, sametlprsln e todos que reportaram issues).

---

## English summary

Unofficial fork of [Aura TV](https://github.com/cookedzera/aura-tv) **v8.0.1** for the **HY320** projector (Amlogic T950S, Android 13). One code change: the `android.intent.category.HOME.JM` category on the home intent filter, because this firmware sends Home as `HOME.JM` (handled only by a stock redirector app). Includes a Portuguese ADB-over-Wi‑Fi installer that installs/updates Aura, sets it as Home, disables the `com.jm.jmlauncher` redirector (reversible) and grants the permissions each feature uses. Release assets: `Aura-8.0.1-hy320.apk` and `instalador-hy320.zip`. Full guide (pt‑BR): [docs/hy320/LEIA-ME.md](docs/hy320/LEIA-ME.md). Fork changes and docs are GPL‑3.0; upstream code is MIT © 2026 iravi. The HY320 firmware exposes unauthenticated root ADB on port 5555 — use it only on a trusted network and turn network debugging off when not needed.

<p align="center"><sub><a href="#top">Voltar ao topo</a> · <a href="https://github.com/vaminc/AuraTv.8_Mod_Hy3xxx/releases">Releases</a> · <a href="https://github.com/cookedzera/aura-tv">Projeto original</a></sub></p>
