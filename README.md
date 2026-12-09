# orbbox

Jogo de ritmo sandbox em HaxeFlixel (Android, Windows, Linux). As musicas sao `.zip` colocados numa pasta (veja abaixo).

## Modos
- **Lanes**: musicas do FNF. O zip precisa ter `Inst.ogg`, `Voices.ogg` (opcional) e o chart `.json` da Psych Engine. Teclas D F J K / setas, ou toque nos 4 quartos da tela.
- **Orbbox**: as notas giram ao redor do circulo; toque (ou ESPACO) quando passarem pela zona no topo. O zip precisa ter a musica `.ogg` (`inst.ogg` ou `song.ogg`) e um `.xml` (veja `examples/exemplo-orbbox.xml`).

Um mesmo zip pode ter os dois charts. So `.ogg` e suportado.

## Criar o repositorio publico e compilar (Termux)
```sh
pkg update && pkg install git gh unzip
gh auth login
unzip orbbox.zip && cd orbbox
git init -b main
git add .
git commit -m "orbbox inicial"
gh repo create orbbox --public --source=. --push
```
O push dispara o GitHub Actions. Acompanhe e baixe:
```sh
gh run watch
gh run download -n orbbox-android      # APK
gh run download -n orbbox-windows
gh run download -n orbbox-linux
```
Se der erro: `gh run view --log-failed` e me mande o final do log.

## Site + Firestore (sem Storage)
O site (`site/index.html`) so guarda nome, descricao e **link** do MediaFire/Drive no Firestore.
```sh
npm i -g firebase-tools
firebase login --no-localhost
firebase deploy          # publica site/ e firestore.rules
```
Musicas enviadas ficam `approved: false`; aprove no console do Firebase (Firestore > songs > campo `approved` = true).
Se o dominio do site for outro, ajuste `source/Config.hx`.

## Onde ficam as musicas
- **Android:** o jogo cria a pasta oculta `.orb` no armazenamento interno (`/storage/emulated/0/.orb`). Coloque os `.zip` la (gerenciador de arquivos com "mostrar ocultos"). Aceite a permissao de arquivos quando o jogo pedir.
- **PC:** o jogo cria a pasta `orb` dentro de Downloads (`Downloads/orb`).

Ao abrir o jogo (ou tocar em ATUALIZAR) os zips novos aparecem na lista. APAGAR MUSICA remove o `.zip` da pasta.
