#!/usr/bin/env bash
# OpenSpecの変更提案ディレクトリについて、承認照合用の版の一覧を出力する。
#
# 使い方: bash artifact-manifest.sh <openspec/changes/<change-id> のパス>
#
# - approval.md は対象外。
# - tasks.md はチェック状態を未完了にそろえてからハッシュを取る
# - 一覧を作れない状態では何も出力せず、終了コード 1 で終了する
set -euo pipefail

die() {
  echo "artifact-manifest: $*" >&2
  exit 1
}

[ "$#" -eq 1 ] || die "usage: artifact-manifest.sh <change-dir>"

for cmd in find sort sed shasum cut; do
  command -v "$cmd" >/dev/null 2>&1 || die "required command not found: $cmd"
done

dir=$1
[ -d "$dir" ] || die "not a directory: $dir"
dir=$(cd "$dir" && pwd -P)

case "$dir" in
  */openspec/changes/archive/*) die "archived change is not supported: $dir" ;;
  */openspec/changes/?*) ;;
  *) die "not an OpenSpec change directory: $dir" ;;
esac

cd "$dir"

if [ -n "$(find . -type l -print -quit)" ]; then
  die "symbolic link found in $dir"
fi

nl=$'\n'
if [ -n "$(find . -name "*${nl}*" -print -quit)" ]; then
  die "file name containing a newline found in $dir"
fi

files=$(find . -type f ! -path ./approval.md | LC_ALL=C sort)
[ -n "$files" ] || die "no artifacts found in $dir"

out=""
while IFS= read -r f; do
  case "$f" in
    ./tasks.md)
      h=$(sed -E 's/^([[:space:]]*- )\[[xX]\]/\1[ ]/' "$f" | shasum -a 256 | cut -d' ' -f1)
      ;;
    *)
      h=$(shasum -a 256 <"$f" | cut -d' ' -f1)
      ;;
  esac
  [ -n "$h" ] || die "failed to hash: $f"
  out+="$h  ${f#./}"$'\n'
done <<<"$files"

printf '%s' "$out"
