#!/usr/bin/env bash
# 将 ANNOVAR Perl 脚本放入 Docker 构建上下文（annovar/）。
# 优先从本机 Galaxy 安装目录复制；也可指定 annovar.latest.tar.gz。
#
# 用法:
#   ./prepare_annovar.sh
#   ./prepare_annovar.sh /path/to/annovar.latest.tar.gz
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${SCRIPT_DIR}/annovar"
GALAXY_ANNOVAR="${GALAXY_ANNOVAR:-/opt/galaxy/server/tools/annovar}"

mkdir -p "$DEST"
rm -f "$DEST"/*.pl

if [ "${1:-}" != "" ]; then
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  tar -xzf "$1" -C "$tmpdir"
  src="$(find "$tmpdir" -maxdepth 2 -name 'table_annovar.pl' -print -quit | xargs -r dirname)"
  if [ -z "${src:-}" ] || [ ! -f "$src/table_annovar.pl" ]; then
    echo "错误: 压缩包中未找到 table_annovar.pl" >&2
    exit 1
  fi
elif [ -d "$GALAXY_ANNOVAR" ] && [ -f "$GALAXY_ANNOVAR/table_annovar.pl" ]; then
  src="$GALAXY_ANNOVAR"
else
  echo "错误: 未找到 ANNOVAR。请设置 GALAXY_ANNOVAR 或传入 annovar.latest.tar.gz" >&2
  exit 1
fi

cp "$src"/*.pl "$DEST/"
chmod +x "$DEST"/*.pl
echo "已写入 $DEST:"
ls -la "$DEST"
