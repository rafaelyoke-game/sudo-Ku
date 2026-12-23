#!/bin/bash
# Membuat patch system call dari sumber kernel yang dipakai Buildroot
set -e
. "$(dirname "$0")/env.sh"
TOKEN=$(tr -cd 'A-Za-z0-9_-' < "$GW/token.txt" | head -c 63)
PATCH="$GW/patches/linux/0001-add-gw-ctxsw-syscall.patch"
rm -f "$PATCH"
br linux-dirclean
br linux-patch
LDIR=$(br -s --no-print-directory printvars VARS=LINUX_DIR | sed -n 's/^LINUX_DIR=//p')
TBL=arch/x86/entry/syscalls/syscall_64.tbl
W=$(mktemp -d)
for f in $TBL kernel/sys.c; do
	mkdir -p "$W/a/$(dirname $f)" "$W/b/$(dirname $f)"
	cp "$LDIR/$f" "$W/a/$f"
	cp "$LDIR/$f" "$W/b/$f"
done
# nomor bebas berikutnya (di bawah rentang x32 yang mulai 512)
NR=$(awk '$1 ~ /^[0-9]+$/ && $1 < 500 && $1 > m {m=$1} END {print m+1}' "$W/a/$TBL")
printf '%s\tcommon\tgw_ctxsw\t\tsys_gw_ctxsw\n' "$NR" >> "$W/b/$TBL"
cat >> "$W/b/kernel/sys.c" <<EOC

/* Kelompok 3: jumlah context switch semua thread sebuah proses */
struct gw_ctxsw {
	__u64 voluntary;
	__u64 involuntary;
	__u32 threads;
	char token[64];
};

SYSCALL_DEFINE2(gw_ctxsw, pid_t, pid, struct gw_ctxsw __user *, uinfo)
{
	struct gw_ctxsw info;
	struct task_struct *p, *t;

	if (pid < 0)
		return -EINVAL;
	memset(&info, 0, sizeof(info));

	rcu_read_lock();
	p = pid ? find_task_by_vpid(pid) : current;
	if (!p) {
		rcu_read_unlock();
		return -ESRCH;
	}
	for_each_thread(p, t) {
		info.voluntary += READ_ONCE(t->nvcsw);
		info.involuntary += READ_ONCE(t->nivcsw);
		info.threads++;
	}
	rcu_read_unlock();

	strscpy(info.token, "$TOKEN", sizeof(info.token));
	if (copy_to_user(uinfo, &info, sizeof(info)))
		return -EFAULT;
	return 0;
}
EOC
mkdir -p "$(dirname "$PATCH")"
(cd "$W"; for f in $TBL kernel/sys.c; do diff -u "a/$f" "b/$f" || [ $? -eq 1 ]; done) > "$PATCH"
echo "#define GW_NR_CTXSW $NR" > "$GW/package/gw-ctxsw-test/src/gw_nr.h"
rm -rf "$W"
br linux-dirclean
echo "Patch dibuat, nomor system call: $NR"
