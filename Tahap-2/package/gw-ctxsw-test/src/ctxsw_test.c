#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/syscall.h>
#include "gw_nr.h"

struct gw_ctxsw {
	unsigned long long voluntary;
	unsigned long long involuntary;
	unsigned int threads;
	char token[64];
};

int main(int argc, char **argv)
{
	pid_t pid = argc > 1 ? (pid_t)atoi(argv[1]) : 0;
	struct gw_ctxsw info;

	if (syscall(GW_NR_CTXSW, pid, &info) != 0) {
		perror("gw_ctxsw");
		return 1;
	}
	printf("token       : %s\n", info.token);
	printf("pid         : %d\n", pid ? pid : getpid());
	printf("thread      : %u\n", info.threads);
	printf("voluntary   : %llu\n", info.voluntary);
	printf("involuntary : %llu\n", info.involuntary);
	return 0;
}
