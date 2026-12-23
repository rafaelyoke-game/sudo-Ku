GW="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BR="${BR:-$HOME/buildroot}"
O="${O:-$HOME/output-gw}"
br() { make -C "$BR" O="$O" BR2_EXTERNAL="$GW" "$@"; }
