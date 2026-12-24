
#!/bin/bash
set -e

. ./settings.cfg

mkdir -p server
cd server

[[ -z "$versiontype" ]] && echo "no versiontype?" && exit 1

case $versiontype in

fabric)
  echo "Downloading Minecraft $mcversion Fabric..."
  [[ -z "$jarlink" ]] && echo "no fabric link?" && exit 1
  wget -q -O fabric-installer.jar "$jarlink"
  java -jar fabric-installer.jar server $([[ -n "$mcversion" ]] && echo "-mcversion $mcversion") -downloadMinecraft
  ;;

forge)
  echo "Downloading Minecraft Forge..."
  [[ -z "$jarlink" ]] && echo "no forge link?" && exit 1
  wget -q -O forge-installer.jar "$jarlink"
  java -jar forge-installer.jar --installServer
  ;;

neoforge)
  echo "Installing NeoForge for Minecraft $mcversion..."

  [[ -z "$neoforgeversion" ]] && echo "Missing neoforgeversion!" && exit 1

  installer="neoforge-${neoforgeversion}-installer.jar"
  url="https://maven.neoforged.net/releases/net/neoforged/neoforge/${neoforgeversion}/${installer}"

  wget -q -O "$installer" "$url"
  java -jar "$installer" --installServer

  [[ ! -f run.sh ]] && echo "run.sh was not created!" && exit 1
  chmod +x run.sh
  ;;

vanilla)
  version_manifest_url="https://piston-meta.mojang.com/mc/game/version_manifest.json"
  tmp="version_manifest.json"
  curl -Ss -o "$tmp" "$version_manifest_url"

  if [[ -n "$mcversion" ]]; then
    latest_version=$mcversion
  else
    latest_version=$(jq -r .latest.release "$tmp")
  fi

  latest_manifest_url=$(jq -r ".versions[] | select(.id == \"$latest_version\") | .url" "$tmp")
  manifest="/tmp/manifest.$latest_version.json"
  curl -Ss -o "$manifest" "$latest_manifest_url"
  jar_url=$(jq -r ".downloads.server.url" "$manifest")

  curl -Ss -o server.jar "$jar_url"
  ;;

custom)
  echo "Downloading custom Minecraft..."
  [[ -z "$jarlink" ]] && echo "no custom link?" && exit 1
  wget -q -O server.jar "$jarlink"
  ;;

none)
  echo "NOT downloading Minecraft"
  [[ ! -f server.jar ]] && echo "server.jar not found" && exit 1
  ;;

*)
  echo "Unknown Minecraft version type: $versiontype"
  echo "Usage: fabric forge neoforge vanilla custom none"
  exit 1
  ;;
esac

cd ..

sed -i '/^jar=/d' settings.cfg

if [[ "$versiontype" == "neoforge" ]]; then
  echo "jar=run.sh" >> settings.cfg
elif [[ "$versiontype" == "fabric" ]]; then
  echo "jar=fabric-server-launch.jar" >> settings.cfg
elif [[ "$versiontype" == "vanilla" || "$versiontype" == "custom" || "$versiontype" == "none" ]]; then
  echo "jar=server.jar" >> settings.cfg
fi

echo "Installation configured successfully!"

