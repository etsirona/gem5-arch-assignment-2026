/* sum.c - Υπολογίζει το 1 + 2 + ... + N με βρόχο (Μέρος 1, ερώτημα 3) */
#include <stdio.h>    /* για το printf */
#include <stdlib.h>   /* για το atoll */

int main(int argc, char *argv[])
{
    if (argc < 2) {                        /* έλεγχος: δόθηκε το N; */
        printf("Usage: %s N\n", argv[0]);
        return 1;
    }

    long long n = atoll(argv[1]);          /* μετατροπή του ορίσματος σε αριθμό */

    /* volatile: αναγκάζει τον compiler να κρατήσει τον βρόχο
       και να μην τον αντικαταστήσει με τον τύπο N(N+1)/2 */
    volatile long long sum = 0;

    for (long long i = 1; i <= n; i++)     /* βρόχος από 1 έως N */
        sum += i;

    printf("Sum(1..%lld) = %lld\n", n, sum);
    return 0;
}
