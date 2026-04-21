#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
用法:
  find_dirs_with_proxy.sh [ROOT] [PATTERN] [--names-only]

说明:
  递归查找 ROOT 目录下“目录名包含 PATTERN”的目录。
  默认 ROOT="."，PATTERN="proxy"。

例子:
  ./find_dirs_with_proxy.sh /path/to/search
  ./find_dirs_with_proxy.sh . proxy --names-only
EOF
}

root="."
pattern="proxy"
names_only="0"

for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    --names-only) names_only="1" ;;
    *)
      if [[ "$root" == "." && "$pattern" == "proxy" ]]; then
        root="$arg"
      elif [[ "$pattern" == "proxy" ]]; then
        pattern="$arg"
      else
        echo "未知参数: $arg" >&2
        usage >&2
        exit 2
      fi
      ;;
  esac
done

if [[ ! -d "$root" ]]; then
  echo "ROOT 不是目录: $root" >&2
  exit 2
fi

if [[ "$names_only" == "1" ]]; then
  find "$root" -type d -iname "*${pattern}*" -exec basename {} \; 2>/dev/null | sort -u
else
  find "$root" -type d -iname "*${pattern}*" 2>/dev/null
fi
