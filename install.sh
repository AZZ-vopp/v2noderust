#!/bin/bash
# Tải bản ZNode cho web cũ (V2Board / v2b-zic / ZicBoard) mới nhất từ GitHub, kiểm mã SHA-256 rồi chạy trình cài trong gói.
#   bash <(curl -fsSL https://raw.githubusercontent.com/AZZ-vopp/v2noderust/main/install.sh) --api-host https://ten-mien-web --node-id 12,13
# Mọi tham số được chuyển cho cai-web-cu.sh. Chọn bản khác bản mới nhất: đặt ZNODE_VERSION=v1.43.0
set -uo pipefail; umask 022
PATH=/usr/sbin:/usr/bin:/sbin:/bin; export PATH
REPO=https://github.com/AZZ-vopp/v2noderust
say() { builtin echo "[tải] $*"; }
die() { builtin echo "[tải] DỪNG: $*" >&2; exit 1; }

main() {
  [[ $EUID == 0 ]] || die "cần quyền root (gõ sudo -i rồi chạy lại)"
  [[ $(uname -s) == Linux ]] || die "chỉ cài được trên VPS Linux"
  local arch v name dir rc c
  case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) die "chưa có bản cho máy $(uname -m)" ;;
  esac
  for c in curl tar gzip sha256sum; do command -v $c >/dev/null || die "thiếu lệnh $c, cài nó rồi chạy lại"; done
  v="${ZNODE_VERSION:-}"
  if [[ -z $v ]]; then
    v="$(curl -fsSL --retry 3 --connect-timeout 10 -m 60 -o /dev/null -w '%{url_effective}' "$REPO/releases/latest")" || die "không hỏi được GitHub bản mới nhất"
    v="${v##*/}"
  fi
  [[ $v =~ ^v[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$ ]] || die "không rõ phiên bản: $v"
  name="znode-web-cu-$v-$arch"
  # not /tmp: some VPSes do not let programs run from there
  dir="$(mktemp -d /usr/local/znode-tai.XXXXXX)" || die "không tạo được thư mục tạm trong /usr/local"
  trap "rm -rf '$dir'" EXIT; trap 'exit 130' INT; trap 'exit 143' TERM HUP
  say "tải $name"
  for c in "$name.tar.gz" "$name.tar.gz.sha256"; do
    curl -fsSL --retry 3 --connect-timeout 10 -m 600 -o "$dir/$c" "$REPO/releases/download/$v/$c" || die "không tải được $c"
  done
  ( cd "$dir" && sha256sum -c --quiet "$name.tar.gz.sha256" ) || die "gói tải về không khớp mã SHA-256, thử lại"
  tar -xzf "$dir/$name.tar.gz" -C "$dir" --no-same-owner || die "không giải nén được (đầy ổ đĩa?)"
  bash "$dir/$name/cai-web-cu.sh" "$@"; rc=$?
  exit $rc
}
main "$@"
