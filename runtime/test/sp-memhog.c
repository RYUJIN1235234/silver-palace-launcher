/* sp-memhog: hold memory so that a Mac has as little left as a smaller one (test only).
 *
 *   cc -O2 -o sp-memhog sp-memhog.c
 *   ./sp-memhog <MB> [seconds]     default 8192 MB, 600 seconds
 *
 * The memory is filled with random bytes (so macOS cannot compress it) and locked (so it cannot be
 * paged out). If locking is refused, every page is touched again and again instead, which keeps it
 * in use but lets macOS swap it under pressure; the first line of output says which.
 * Ends, and gives the memory back, on SIGTERM or SIGINT or after the given seconds, whichever
 * comes first: it cannot be left behind.
 */
#include <errno.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>

#define CHUNK ((size_t)64 << 20)

static volatile sig_atomic_t stop;

static void on_signal( int sig )
{
    (void)sig;
    stop = 1;
}

int main( int argc, char **argv )
{
    size_t mb = argc > 1 ? strtoull( argv[1], NULL, 10 ) : 8192;
    long seconds = argc > 2 ? atol( argv[2] ) : 600;
    size_t count = (mb + 63) / 64, held = 0, i, j;
    uint64_t x = 0x9e3779b97f4a7c15ull;
    int locked = 1, lock_errno = 0;
    time_t end = time( NULL ) + seconds;
    char **chunks = calloc( count ? count : 1, sizeof(*chunks) );

    if (!chunks || !mb || seconds <= 0)
    {
        fprintf( stderr, "usage: sp-memhog <MB> [seconds]\n" );
        return 2;
    }
    signal( SIGTERM, on_signal );
    signal( SIGINT, on_signal );
    for (i = 0; i < count && !stop; i++)
    {
        uint64_t *p = mmap( NULL, CHUNK, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0 );
        if (p == MAP_FAILED)
        {
            fprintf( stderr, "sp-memhog: no more memory after %zu MB: %s\n", held, strerror( errno ) );
            break;
        }
        for (j = 0; j < CHUNK / sizeof(*p); j++)
        {
            x ^= x << 13; x ^= x >> 7; x ^= x << 17;   /* xorshift64 */
            p[j] = x;
        }
        if (locked && mlock( p, CHUNK ))
        {
            locked = 0;
            lock_errno = errno;
        }
        chunks[i] = (char *)p;
        held += 64;
    }
    if (locked) printf( "sp-memhog: holding %zu MB, locked, for at most %ld s\n", held, seconds );
    else printf( "sp-memhog: holding %zu MB, NOT locked (%s): touching it instead, for at most %ld s\n",
                 held, strerror( lock_errno ), seconds );
    fflush( stdout );
    while (!stop && time( NULL ) < end)
    {
        if (!locked)
            for (i = 0; i < count && chunks[i] && !stop; i++)
                for (j = 0; j < CHUNK; j += 4096) chunks[i][j]++;
        sleep( 1 );
    }
    printf( "sp-memhog: done, %zu MB given back\n", held );
    return 0;
}
