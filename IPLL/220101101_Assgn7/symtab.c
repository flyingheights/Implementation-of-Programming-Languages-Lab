#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>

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
void insertSymbol(char *name, TypeSpecifier type, int scope, SymbolKind kind, int isConst);
Symbol* lookupSymbol(const char *name, int scope);
void printSymbolTable(void);
void freeSymbolTable(void);
void printGrammarOutput(const char *format, ...);

#define TABLE_SIZE 211

static Symbol *symbolTable[TABLE_SIZE];
static FILE *outputFile = NULL;

static unsigned int hash(const char *name) {
    unsigned int h = 0;
    while (*name)
        h = (h << 2) + (unsigned char)*name++;
    return h % TABLE_SIZE;
}

void initSymbolTable(void) {
    // Open the output file at the beginning
    outputFile = fopen("symtab.txt", "w");
    if (!outputFile) {
        // Silent failure - don't print anything to terminal
        exit(1);
    }
    
    for (int i = 0; i < TABLE_SIZE; i++) {
        symbolTable[i] = NULL;
    }
}

void insertSymbol(char *name, TypeSpecifier type, int scope, SymbolKind kind, int isConst) {
    unsigned int index = hash(name);
    Symbol *entry = (Symbol *) malloc(sizeof(Symbol));
    if (!entry) {
        // Don't print to stderr
        if (outputFile) {
            fprintf(outputFile, "Out of memory\n");
            fclose(outputFile);
        }
        exit(1);
    }
    entry->name = strdup(name);
    entry->type = type;
    entry->scope = scope;
    entry->kind = kind;
    entry->isConst = isConst;
    entry->next = symbolTable[index];
    symbolTable[index] = entry;
}

Symbol* lookupSymbol(const char *name, int scope) {
    unsigned int index = hash(name);
    Symbol *entry = symbolTable[index];
    while (entry) {
        if (strcmp(entry->name, name) == 0 && entry->scope == scope)
            return entry;
        entry = entry->next;
    }
    return NULL;
}

void printSymbolTable(void) {
    if (!outputFile) return;
    
    fprintf(outputFile, "\n----- Symbol Table -----\n");
    for (int i = 0; i < TABLE_SIZE; i++) {
        Symbol *entry = symbolTable[i];
        while (entry) {
            fprintf(outputFile, "Name: %-15s Type: ", entry->name);
            switch (entry->type) {
                case TYPE_VOID:  fprintf(outputFile, "void"); break;
                case TYPE_CHAR:  fprintf(outputFile, "char"); break;
                case TYPE_INT:   fprintf(outputFile, "int"); break;
                case TYPE_FLOAT: fprintf(outputFile, "float"); break;
                default:         fprintf(outputFile, "unknown"); break;
            }
            fprintf(outputFile, ", Scope: %d, Kind: ", entry->scope);
            if (entry->kind == SYMBOL_VARIABLE)
                fprintf(outputFile, "variable");
            else if (entry->kind == SYMBOL_FUNCTION)
                fprintf(outputFile, "function");
            else
                fprintf(outputFile, "unknown");
            if (entry->isConst)
                fprintf(outputFile, ", const");
            fprintf(outputFile, "\n");
            entry = entry->next;
        }
    }
}

void printGrammarOutput(const char *format, ...) {
    if (!outputFile) return;
    
    va_list args;
    va_start(args, format);
    vfprintf(outputFile, format, args);
    va_end(args);
}

void freeSymbolTable(void) {
    for (int i = 0; i < TABLE_SIZE; i++) {
        Symbol *entry = symbolTable[i];
        while (entry) {
            Symbol *temp = entry;
            entry = entry->next;
            free(temp->name);
            free(temp);
        }
        symbolTable[i] = NULL;
    }
}