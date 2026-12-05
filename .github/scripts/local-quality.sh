#!/usr/bin/env bash
set -euo pipefail

pnpm install --frozen-lockfile
config=$(pnpm exec expo-modules-autolinking react-native-config --platform ios)
if grep -q "'react-native-svg'" <<< "$config"; then
  echo "react-native-svg is incompatible with this React Native version" >&2
  exit 1
fi
pnpm check
pnpm even:g2:pack
pnpm lint
pnpm test
python3 -m unittest discover -s scripts -p 'test_deploy_server.py'
