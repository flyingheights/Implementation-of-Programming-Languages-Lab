# Compiler and flags
CC = gcc
CFLAGS = -Wall -Wextra -g -Wno-unused-function -I.

# Flex and Bison
LEX = flex
YACC = bison -d

# Files
LEX_FILE = main_lexer.l
YACC_FILE = main_parser.y
MAIN_FILE = func.c
SYMBOL_FILE = symtab.c

# Generated files
LEX_OUTPUT = lex.yy.c
YACC_OUTPUT_C = parser.tab.c
YACC_OUTPUT_H = parser.tab.h

# Executable name
EXECUTABLE = a7_220101101

# Build rules
all: $(EXECUTABLE)

$(EXECUTABLE): $(YACC_OUTPUT_C) $(LEX_OUTPUT) $(MAIN_FILE) $(SYMBOL_FILE)
	$(CC) $(CFLAGS) -o $(EXECUTABLE) $(YACC_OUTPUT_C) $(LEX_OUTPUT) $(MAIN_FILE) $(SYMBOL_FILE) -lfl

# Generate lex.yy.c using Flex
$(LEX_OUTPUT): $(LEX_FILE) $(YACC_OUTPUT_H)
	$(LEX) -o $(LEX_OUTPUT) $(LEX_FILE)

# Generate parser.tab.c and parser.tab.h using Bison
$(YACC_OUTPUT_C) $(YACC_OUTPUT_H): $(YACC_FILE)
	$(YACC) -o $(YACC_OUTPUT_C) $(YACC_FILE)

clean:
	rm -f $(LEX_OUTPUT) $(YACC_OUTPUT_C) $(YACC_OUTPUT_H) $(EXECUTABLE) symtab.txt

run: $(EXECUTABLE)
	./$(EXECUTABLE) check.mc

.PHONY: all clean run