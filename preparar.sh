#!/usr/bin/env bash
# Descarga una versión de Metrolist, le pone el commit del MP3 y hace que busque sus actualizaciones en este repositorio.
# Uso: preparar.sh <versión> <carpeta> <mp3-fork.bundle> <usuario/repositorio>
set -euo pipefail
tag=$1
bundle=$(realpath "$3")
repository=$4
jvm=gradle/gradle-daemon-jvm.properties
android=androidApp/src/main/kotlin/com/metrolist/android

git clone -q --filter=blob:none --no-checkout https://github.com/MetrolistGroup/Metrolist.git "$2"
cd "$2"
git config user.name metrolist-mp3
git config user.email metrolist-mp3@localhost
# El commit del que parte el MP3 puede faltar si Metrolist rehízo su historial.
base=$(sed -n '/^$/q;s/^-\([0-9a-f]\{40\}\).*/\1/p' "$bundle" | head -1)
git cat-file -e "$base^{commit}" 2>/dev/null || git fetch -q --filter=blob:none origin "$base"
git fetch -q "$bundle" feat/mp3-download:refs/mp3/original
git checkout -q -B feat/mp3-download "$tag"

if ! git cherry-pick refs/mp3/original > /dev/null 2>&1; then
  conflicts=$(git diff --name-only --diff-filter=U)
  if [[ "$conflicts" != "$jvm" ]]; then
    echo "::error::Metrolist $tag cambió las mismas partes que el MP3: ${conflicts//$'\n'/, }"
    exit 1
  fi
  # Metrolist cambia este archivo con cada Java nuevo; el MP3 solo le agrega la edición.
  git show "$tag:$jvm" | sed '/^toolchainVendor=/d' > "$jvm"
  echo 'toolchainVendor=ADOPTIUM' >> "$jvm"
  git add "$jvm"
  git -c core.editor=true cherry-pick --continue > /dev/null
fi

for menu in Song Album Playlist Player; do
  grep -q 'rememberMp3DownloadAction(' "$android/ui/menu/${menu}Menu.kt" ||
    { echo "::error::El menú $menu ya no tiene la descarga en MP3"; exit 1; }
done

updater="$android/update/AppUpdateManager.kt"
sed -i "s#api.github.com/repos/MetrolistGroup/Metrolist/#api.github.com/repos/$repository/#g" "$updater"
[[ $(grep -c "api.github.com/repos/$repository/releases" "$updater") -ge 1 ]] && ! grep -q 'repos/MetrolistGroup/' "$updater" ||
  { echo "::error::No se pudo cambiar dónde busca las actualizaciones"; exit 1; }

git submodule update -q --init --depth 1
echo "Metrolist $tag listo con MP3"
