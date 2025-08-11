CC = gcc
FLEX = flex
CFLAGS = -Wall

all: a6it a6nit

a6it: a6it_220101101.l
	$(FLEX) -o a6it_220101101.yy.c a6it_220101101.l
	$(CC) $(CFLAGS) -o part1 a6it_220101101.yy.c -lfl

a6nit: a6nit_220101101.l
	$(FLEX) -o a6nit_220101101.yy.c a6nit_220101101.l
	$(CC) $(CFLAGS) -o part2 a6nit_220101101.yy.c -lfl

clean:
	rm -f a6it_220101101.yy.c a6nit_220101101.yy.c part1 part2 output_1.txt output_2.txt sym_tab_1.txt sym_tab_2.txt
