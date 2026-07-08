#!/bin/bash
# Заливка всех репо gta4l LOS18.1 на GitHub.
# Использование:  ./push-to-github.sh <твой_github_логин> [https|ssh]
# Перед запуском создай на GitHub 6 ПУСТЫХ репозиториев (без README):
#   android_device_samsung_gta4l   android_device_samsung_gta4l-common
#   android_vendor_samsung_gta4l   android_vendor_samsung_gta4l-common   (→ private, DMCA)
#   android_kernel_samsung_sm6115  gta4l-los18.1
# Либо, если есть gh CLI (gh auth login):  раскомментируй строки `gh repo create`.
set -e
USER="${1:?укажи github-логин: ./push-to-github.sh USER [https|ssh]}"
PROTO="${2:-https}"
LOS=/home/serj/android/lineage18
META=/home/serj/android/gta4l-los18.1

url() { if [ "$PROTO" = ssh ]; then echo "git@github.com:$USER/$1.git"; else echo "https://github.com/$USER/$1.git"; fi; }

# путь:репо:ветка  (private-репо помечены комментом)
push_repo() { # $1=path $2=reponame $3=branch
  local dir="$1" name="$2" br="$3"
  echo "=== $name ($br) ==="
  # gh repo create "$USER/$name" --private --source="$dir" --remote=origin 2>/dev/null || true
  git -C "$dir" remote remove origin 2>/dev/null || true
  git -C "$dir" remote add origin "$(url "$name")"
  git -C "$dir" push -u origin "$br"
}

# 1) подставить логин в манифест
sed -i "s#https://github.com/YOURUSER/#https://github.com/$USER/#" "$META/snippets/gta4l.xml" 2>/dev/null || true

# 2) device + kernel (public ок)
push_repo "$LOS/device/samsung/gta4l"        android_device_samsung_gta4l        lineage-18.1
push_repo "$LOS/device/samsung/gta4l-common" android_device_samsung_gta4l-common lineage-18.1
push_repo "$LOS/kernel/samsung/sm6115"       android_kernel_samsung_sm6115       lineage-18.1
# 3) vendor (сделай эти репо PRIVATE на GitHub!)
push_repo "$LOS/vendor/samsung/gta4l"        android_vendor_samsung_gta4l        lineage-18.1
push_repo "$LOS/vendor/samsung/gta4l-common" android_vendor_samsung_gta4l-common lineage-18.1
# 4) мета (public)
push_repo "$META"                            gta4l-los18.1                       main

echo "ГОТОВО. Проверь https://github.com/$USER?tab=repositories"
