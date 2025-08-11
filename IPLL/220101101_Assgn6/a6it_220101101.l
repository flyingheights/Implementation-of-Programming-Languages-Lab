%option noyywrap
%option noinput nounput

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Token type definitions */
enum TokenType {
    KEYWORD = 256,
    IDENTIFIER,
    INT_CONSTANT,
    FLOAT_CONSTANT,
    CHAR_CONSTANT,
    STRING_LITERAL,
    PUNCTUATOR,
    MULTI_LINE_COMMENT,
    SINGLE_LINE_COMMENT,
    INVALID_TOKEN
};

char* TokenIdx[] = {
    "KEYWORD", 
    "IDENTIFIER", 
    "INT_CONSTANT", 
    "FLOAT_CONSTANT",
    "CHAR_CONSTANT", 
    "STRING_LITERAL", 
    "PUNCTUATOR", 
    "MULTI_LINE_COMMENT", 
    "SINGLE_LINE_COMMENT", 
    "INVALID_TOKEN"
};

/* Hash table for symbol table */
#define HASH_TABLE_SIZE 101  // Prime number for better distribution

typedef struct Symbol {
    char *lexeme;
    int token;
    struct Symbol *next; // Chaining for collision handling
} Symbol;

Symbol* symbolTable[HASH_TABLE_SIZE] = {NULL};

/* Hash function */
unsigned int hash(const char *str) {
    unsigned int hash = 5381; // Common hash seed
    int c;
    while ((c = *str++))
        hash = ((hash << 5) + hash) + c; // hash * 33 + c
    return hash % HASH_TABLE_SIZE;
}

/* Insert symbol into hash table */
Symbol* insert_symbol(const char *lexeme, int token) {
    unsigned int index = hash(lexeme);
    Symbol *cur = symbolTable[index];

    while (cur) {
        if (strcmp(cur->lexeme, lexeme) == 0)
            return cur; // Symbol already exists
        cur = cur->next;
    }

    // Allocate new symbol entry
    Symbol *newSymbol = (Symbol *)malloc(sizeof(Symbol));
    if (!newSymbol) {
        fprintf(stderr, "Memory allocation error\n");
        exit(1);
    }
    newSymbol->lexeme = strdup(lexeme);
    newSymbol->token = token;
    newSymbol->next = symbolTable[index]; // Insert at head (chaining)
    symbolTable[index] = newSymbol;

    return newSymbol;
}

/* Print the symbol table */
void print_symbol_table() {
    printf("\n--- Symbol Table ---\n");
    for (int i = 0; i < HASH_TABLE_SIZE; i++) {
        Symbol *cur = symbolTable[i];
        while (cur) {
            printf("Lexeme: %s, Token: %d\n", cur->lexeme, cur->token);
            cur = cur->next;
        }
    }
}

FILE *outfile;  // Global file pointer for output

/* Print the symbol table to a file */
void print_symbol_table_to_file(FILE *fp) {
    fprintf(fp, "\n--- Symbol Table ---\n");
    for (int i = 0; i < HASH_TABLE_SIZE; i++) {
        Symbol *cur = symbolTable[i];
        while (cur) {
            fprintf(fp, "Lexeme: %s, Token: %s\n", cur->lexeme, TokenIdx[cur->token - 256]);
            cur = cur->next;
        }
    }
}

/* Free allocated memory for symbol table */
void free_symbol_table() {
    for (int i = 0; i < HASH_TABLE_SIZE; i++) {
        Symbol *cur = symbolTable[i];
        while (cur) {
            Symbol *temp = cur;
            cur = cur->next;
            free(temp->lexeme);
            free(temp);
        }
        symbolTable[i] = NULL;
    }
}

%}

%x MULTI_LINE_COMM
%x SINGLE_LINE_COMM

/* Regular Expression Definitions */
KEYWORD                 "char"|"else"|"for"|"if"|"int"|"return"|"void"|"float"|"integer"|"const"|"while"|"bool"|"do"|"begin"|"end"
IDENTIFIER              [a-zA-Z_][a-zA-Z0-9_]*
DIGIT                   [0-9]
DIGIT_SEQUENCE          [0-9]+
NONZERO_DIGIT           [1-9]
SIGN                    [+-]
INT_CONSTANT            {SIGN}?{NONZERO_DIGIT}{DIGIT}*|"0"
EXPONENT_PART           [eE][+-]?{DIGIT_SEQUENCE}
FLOAT_CONSTANT          ({DIGIT_SEQUENCE}"."{DIGIT_SEQUENCE}{EXPONENT_PART}?)|({DIGIT_SEQUENCE}{EXPONENT_PART})
ESCAPE_SEQUENCE         \\\\.|\\[abfnrtv\'\"?]
C_CHAR                  [^\'\n\\]|{ESCAPE_SEQUENCE}
C_CHAR_SEQUENCE         ({C_CHAR})+
CHAR_CONSTANT           \'{C_CHAR_SEQUENCE}\'
STRING_LITERAL          \"([^\"\n\\]|{ESCAPE_SEQUENCE})*\"
PUNCTUATOR              "["|"]"|"{"|"}"|"("|")"|"->"|"&"|"*"|"+"|"-"|"/"|"%"|"!"|"?"|"<"|">"|"<="|">="|"=="|"!="|"&&"|"||"|"="|":"|";"|","
WHITESPACE              [ \t\r]+
NEWLINE                 \n

%%

{KEYWORD}               { return KEYWORD; }
{IDENTIFIER}            { return IDENTIFIER; }
{INT_CONSTANT}          { return INT_CONSTANT; }
{FLOAT_CONSTANT}        { return FLOAT_CONSTANT; }
{CHAR_CONSTANT}         { return CHAR_CONSTANT; }
{STRING_LITERAL}        { return STRING_LITERAL; }
{PUNCTUATOR}            { return PUNCTUATOR; }

"/*"                    { BEGIN(MULTI_LINE_COMM); }
<MULTI_LINE_COMM>"*/"   { BEGIN(INITIAL); return MULTI_LINE_COMMENT; }
<MULTI_LINE_COMM>{NEWLINE} { yylineno++; }
<MULTI_LINE_COMM>.      { /* ignore multi-line comments */ }

"//"                    { BEGIN(SINGLE_LINE_COMM); }
<SINGLE_LINE_COMM>{NEWLINE} { BEGIN(INITIAL); yylineno++; return SINGLE_LINE_COMMENT; }
<SINGLE_LINE_COMM>.     { /* ignore single-line comments */ }

{WHITESPACE}            { /* ignore whitespaces */ }
{NEWLINE}               { yylineno++; }
.                       { return INVALID_TOKEN; }

%%

int main() {
    outfile = fopen("output_1.txt", "w");
    if (!outfile) {
        perror("Unable to open output_1.txt");
        exit(1);
    }

    FILE *symfile = fopen("sym_tab_1.txt", "w");
    if (!symfile) {
        perror("Unable to open sym_tab_1.txt");
        exit(1);
    }

    int token;
    while ((token = yylex())) {
        if (token == KEYWORD) {
            fprintf(outfile, "<KEYWORD, %s>\n", yytext);
        } 
        else if (token == IDENTIFIER) {
            insert_symbol(yytext, IDENTIFIER);
            fprintf(outfile, "<IDENTIFIER, %s>\n", yytext);
        } 
        else if (token == INT_CONSTANT) {
            insert_symbol(yytext, INT_CONSTANT);
            fprintf(outfile, "<INT_CONSTANT, %s>\n", yytext);
        } 
        else if (token == FLOAT_CONSTANT) {
            insert_symbol(yytext, FLOAT_CONSTANT);
            fprintf(outfile, "<FLOAT_CONSTANT, %s>\n", yytext);
        } 
        else if (token == CHAR_CONSTANT) {
            fprintf(outfile, "<CHAR_CONSTANT, %s>\n", yytext);
        } 
        else if (token == STRING_LITERAL) {
            fprintf(outfile, "<STRING_LITERAL, %s>\n", yytext);
        } 
        else if (token == PUNCTUATOR) {
            fprintf(outfile, "<PUNCTUATOR, %s>\n", yytext);
        } 
        else if (token == MULTI_LINE_COMMENT) {
            fprintf(outfile, "<MULTI_LINE_COMMENT>\n");
        } 
        else if (token == SINGLE_LINE_COMMENT) {
            fprintf(outfile, "<SINGLE_LINE_COMMENT>\n");
        } 
        else {
            fprintf(outfile, "<INVALID_TOKEN, %s>\n", yytext);
        }
    }

    // Print the symbol table to a separate file
    print_symbol_table_to_file(symfile);

    fclose(outfile);
    fclose(symfile);
    
    printf("Lexical analysis results in output_1.txt\n");
    printf("Symbol table stored in sym_tab_1.txt\n");

    free_symbol_table();
    return 0;
}


