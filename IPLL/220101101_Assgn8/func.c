#include <stdio.h>
#include <stdlib.h>

/* Enumeration for basic types */
typedef enum {
    TYPE_VOID,
    TYPE_CHAR,
    TYPE_INT,
    TYPE_FLOAT
} TypeSpecifier;

/* Enumeration for symbol kinds */
typedef enum {
    SYMBOL_VARIABLE,
    SYMBOL_FUNCTION
} SymbolKind;

/* Structure for a symbol table entry */
typedef struct Symbol {
    char *name;
    TypeSpecifier type;
    int scope;  // 0 for global, etc.
    SymbolKind kind;
    int isConst;  // 1 if const, 0 if not
    struct Symbol *next;
} Symbol;

/* Function prototypes */
void initSymbolTable(void);
/* Updated: pass an extra parameter for the const flag */
void insertSymbol(char *name, TypeSpecifier type, int scope, SymbolKind kind, int isConst);
Symbol* lookupSymbol(const char *name, int scope);
void printSymbolTable(void);
void freeSymbolTable(void);

extern int yyparse();
extern FILE *yyin;  // Declare yyin to specify input source

int main(int argc, char **argv) {
    printf("Parsing in progress\n\n");

    if (argc > 1) {
        yyin = fopen(argv[1], "r");  // Set yyin to the input file
        if (!yyin) {
            perror("Could not open file");
            return 1;
        }
    }

    initSymbolTable();
    yyparse();  // Start parsing
    printSymbolTable();

    return 0;
}