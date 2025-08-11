%{
    #include <stdio.h>
    #include <ctype.h>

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

    extern int yylex();
    extern char* yytext;
    extern int yylineno;
    void yyerror(char *s);

    /* Global variable to hold the current type from a declaration */
    TypeSpecifier currentType = TYPE_INT;  // default value
    int savedScope = -1;
    int currentScope = 0;  // 0 = global scope
    int currentConst = 0;

%}

/* defined for semantic assignment later */
%union {
    int integer;
    char character;
    char *string_ptr;
    float decimal;
}

%token CHAR ELSE FOR IF NOT ADDRESS INT RETURN FLOAT VOID CONST
%token <string_ptr> IDENTIFIER
%token <integer> INTEGER_CONSTANT
%token <character> CHARACTER_CONSTANT
%token <string_ptr> STRING_LITERAL
%token <decimal> FLOAT_CONSTANT

%left L_SQUARE_BRACKET R_SQUARE_BRACKET ARROW   /* High precedence */
%left POST_INCREMENT POST_DECREMENT  /* x++, x-- (lower precedence) */
%right PRE_INCREMENT PRE_DECREMENT  /* ++x, --x (higher precedence) */

%token L_CURLY_BRACKET R_CURLY_BRACKET 
%left MULTIPLY DIVIDE MODULO 
%left ADD SUBTRACT
%left LESS_THAN LESS_THAN_EQUAL GREATER_THAN GREATER_THAN_EQUAL
%left EQUAL NOT_EQUAL
%left LOGICAL_AND LOGICAL_OR
%right QUESTION_MARK COLON
%right ASSIGN

%token L_PARENTHESIS R_PARENTHESIS
%token SEMICOLON COMMA

%nonassoc R_PARENTHESIS
%nonassoc ELSE
%type <string_ptr> identifier_opt
%expect 1

%start translation_unit

%%
// ===================================
// EXPRESSIONS
// ===================================
primary_expression: IDENTIFIER																			{ printf("Line %d: primary-expression → identifier\n",yylineno); }
                  | INTEGER_CONSTANT																	{ printf("Line %d: primary-expression → integer_constant\n",yylineno); }
		          | CHARACTER_CONSTANT																    { printf("Line %d: primary_expression → character_constant\n",yylineno); }
                  | STRING_LITERAL																		{ printf("Line %d: primary-expression → string-literal\n",yylineno); }
                  | FLOAT_CONSTANT
                  | L_PARENTHESIS expression R_PARENTHESIS										        { printf("Line %d: primary-expression → ( expression )\n",yylineno); }
                  ;


postfix_expression: primary_expression																	{ printf("Line %d: postfix-expression → primary-expression\n",yylineno); }
                  | postfix_expression L_SQUARE_BRACKET expression R_SQUARE_BRACKET						{ printf("Line %d: postfix-expression → postfix-expression [ expression ]\n",yylineno); }
                  | postfix_expression L_PARENTHESIS argument_expression_list_opt R_PARENTHESIS			{ printf("Line %d: postfix-expression → postfix-expression ( argument-expression-list-opt )\n",yylineno); }
                  | postfix_expression ARROW IDENTIFIER								                    { printf("Line %d: postfix-expression → postfix-expression -> identifier\n",yylineno); }
                  | postfix_expression POST_INCREMENT                                                   { printf("Line %d: postfix-expression -> increment\n",yylineno); }
                  | postfix_expression POST_DECREMENT                                                   { printf("Line %d: postfix-expression -> decrement\n",yylineno); }
                  ; 

argument_expression_list_opt: argument_expression_list		    { printf("Line %d: argument-expression-list-opt → argument-expression-list\n",yylineno); }
                            |									{ printf("Line %d: argument-expression-list-opt → epsilon\n",yylineno); }
                            ;


argument_expression_list: assignment_expression											{ printf("Line %d: argument-expression-list → assignment-expression\n",yylineno); }
                        | argument_expression_list COMMA assignment_expression          { printf("Line %d: argument-expression-list → argument-expression-list , assignment-expression\n",yylineno); }
                        ;

unary_expression: 
                  postfix_expression					    { printf("Line %d: unary-expression → postfix-expression\n",yylineno); }
                | unary_operator unary_expression		    { printf("Line %d: unary-operator → unary-expression\n",yylineno); }
                ;
                
unary_operator:											
                SUBTRACT		{ printf("Line %d: unary-operator → '-' (Unary minus - Negation)\n", yylineno); }
              | ADDRESS			{ printf("Line %d: unary-operator → '&' (Address-of operator)\n", yylineno); }
              | NOT				{ printf("Line %d: unary-operator → '!' (Logical NOT operator)\n", yylineno); }
              | MULTIPLY		{ printf("Line %d: unary-operator → '*' (Dereference operator)\n", yylineno); }
              | ADD				{ printf("Line %d: unary-operator → '+' (Unary plus - No effect)\n", yylineno); }
              | PRE_INCREMENT   { printf("Line %d: unary-operator → '++' (Unary increment)\n", yylineno); }
              | PRE_DECREMENT   { printf("Line %d: unary-operator → '--' (Unary decrement)\n", yylineno); }
              ;
              

multiplicative_expression: unary_expression																{ printf("Line %d: multiplicative-expression → unary-expression\n",yylineno); }
                         | multiplicative_expression MULTIPLY unary_expression				            { printf("Line %d: multiplicative-expression → multiplicative-expression * unary-expression\n",yylineno); }
                         | multiplicative_expression DIVIDE unary_expression						    { printf("Line %d: multiplicative-expression → multiplicative-expression / unary-expression\n",yylineno); }
                         | multiplicative_expression MODULO unary_expression						    { printf("Line %d: multiplicative-expression → multiplicative-expression %% unary-expression\n",yylineno); }
                         ;

additive_expression: multiplicative_expression															{ printf("Line %d: additive-expression → multiplicative-expression\n",yylineno); }
                   | additive_expression ADD multiplicative_expression									{ printf("Line %d: additive-expression → additive-expression + multiplicative-expression\n",yylineno); }
                   | additive_expression SUBTRACT multiplicative_expression								{ printf("Line %d: additive-expression → additive-expression - multiplicative-expression\n",yylineno); }
                   ;

relational_expression: additive_expression																{ printf("Line %d: relational-expression → additive-expression\n",yylineno); }
                     | relational_expression LESS_THAN additive_expression								{ printf("Line %d: relational-expression → relational-expression < shift-expression\n",yylineno); }
                     | relational_expression GREATER_THAN additive_expression							{ printf("Line %d: relational-expression → relational-expression > shift-expression\n",yylineno); }
                     | relational_expression LESS_THAN_EQUAL additive_expression					    { printf("Line %d: relational-expression → relational-expression <= shift-expression\n",yylineno); }
                     | relational_expression GREATER_THAN_EQUAL additive_expression				        { printf("Line %d: relational-expression → relational-expression >= shift-expression\n",yylineno); }
                     ;
                     
equality_expression: relational_expression																{ printf("Line %d: equality-expression → relational-expression\n",yylineno); }
                   | equality_expression EQUAL relational_expression									{ printf("Line %d: equality-expression → equality-expression == relational-expression\n",yylineno); }
                   | equality_expression NOT_EQUAL relational_expression								{ printf("Line %d: equality-expression → equality-expression != relational-expression\n",yylineno); }
                   ;

logical_and_expression: equality_expression																{ printf("Line %d: logical-AND-expression → equality-expression\n",yylineno); }
                      | logical_and_expression LOGICAL_AND equality_expression						    { printf("Line %d: logical-AND-expression → logical-AND-expression && equality-expression\n",yylineno); }
                      ;

logical_or_expression: logical_and_expression															{ printf("Line %d: logical-OR-expression → logical-AND-expression\n",yylineno); }
                     | logical_or_expression LOGICAL_OR logical_and_expression						    { printf("Line %d: logical-OR-expression → logical_or_expression || logical-AND-expression\n",yylineno); }
                     ;

conditional_expression: logical_or_expression															{ printf("Line %d: conditional-expression → logical-OR-expression\n",yylineno); }
                      | logical_or_expression QUESTION_MARK expression COLON conditional_expression	    { printf("Line %d: conditional-expression → logical-OR-expression ? expression : conditional-expression\n",yylineno); }
                      ;

assignment_expression: conditional_expression															{ printf("Line %d: assignment-expression → conditional-expression\n",yylineno); }
                     | unary_expression ASSIGN assignment_expression									{ printf("Line %d: assignment-expression → unary-expression assignment-operator assignment-expression\n",yylineno); }
                     ;

expression: assignment_expression																		{ printf("Line %d: expression → assignment-expression\n",yylineno); }
          ;

// ===================================
// DECLARATIONS
// ===================================
declaration: type_specifier declarator SEMICOLON                                                        { printf("Line %d: declaration → declaration-specifiers init-declarator-list-opt ;\n",yylineno); }
           | type_specifier init_declarator SEMICOLON                                                   { printf("Line %d: declaration → init-declarator init-declarator-list-opt ;\n",yylineno); }
           | CONST  { currentConst = 1; } type_specifier init_declarator SEMICOLON                      { printf("Line %d: declaration → const declaration-specifiers init-declarator-list-opt ;\n",yylineno); currentConst = 0; }
           ; 

init_declarator: declarator ASSIGN initializer 															{ printf("Line %d: init-declarator → declarator = initializer\n",yylineno); }
               ;

type_specifier: VOID		{ currentType = TYPE_VOID; printf("Line %d: type-specifier → void\n",yylineno); }
              | CHAR		{ currentType = TYPE_CHAR; printf("Line %d: type-specifier → char\n",yylineno); }
              | INT			{ currentType = TYPE_INT; printf("Line %d: type-specifier → int\n",yylineno); }
              | FLOAT       { currentType = TYPE_FLOAT; printf("Line %d: type-specifier → float\n",yylineno); }
              ;

declarator: pointer_opt direct_declarator             { printf("Line %d: declarator → pointer-opt direct-declarator\n",yylineno); }
          ;

pointer_opt: pointer		{ printf("Line %d: pointer-opt → pointer\n",yylineno); }
           |				{ printf("Line %d: pointer-opt → epsilon\n",yylineno); }
           ;

pointer: MULTIPLY 			{ printf("Line %d: pointer →  \n",yylineno); }
       ;

direct_declarator: IDENTIFIER															{ printf("Line %d: direct-declarator → identifier\n",yylineno); insertSymbol($1, currentType, currentScope, SYMBOL_VARIABLE, currentConst); }
		        | IDENTIFIER L_SQUARE_BRACKET INTEGER_CONSTANT R_SQUARE_BRACKET	        { printf("Line %d: direct-declarator → [ INTEGER-CONSTANT ]\n",yylineno);  }
                | IDENTIFIER L_PARENTHESIS parameter_list_opt R_PARENTHESIS			    { printf("Line %d: direct-declarator → ( parameter-type-list )\n",yylineno); }
                ;

parameter_list_opt: parameter_list		    { printf("Line %d: parameter-type-list → parameter-list\n",yylineno); }
                  |                         { printf("Line %d: parameter-type-list → epsilon\n",yylineno); }
                  ;

parameter_list: parameter_declaration								{ printf("Line %d: parameter-list → parameter-declaration\n",yylineno); }
              | parameter_list COMMA parameter_declaration			{ printf("Line %d: parameter-list → parameter-list , parameter-declaration\n",yylineno); }
              ;

identifier_opt: IDENTIFIER              { printf("Line %d: identifier-opt → IDENTIFIER\n",yylineno); $$ = $1; }
              |                         { printf("Line %d: identifier-opt → epsilon\n",yylineno); $$ = NULL; }
              ;

parameter_declaration: type_specifier pointer_opt identifier_opt		{   
                                                                            if ($3 != NULL) {
                                                                                insertSymbol($3, currentType, currentScope, SYMBOL_VARIABLE, currentConst);
                                                                            }
                                                                            printf("Line %d: parameter-declaration → declaration-specifiers declarator\n",yylineno);
                                                                        }
                     ;

initializer: assignment_expression			{ printf("Line %d: initializer → assignment-expression\n",yylineno); }
           ;

// ===================================
// STATEMENTS
// ===================================
statement: compound_statement			    { printf("Line %d: statement → compound-statement\n",yylineno); }
         | expression_statement			    { printf("Line %d: statement → expression-statement\n",yylineno); }
         | selection_statement			    { printf("Line %d: statement → selection-statement\n",yylineno); }
         | iteration_statement			    { printf("Line %d: statement → iteration-statement\n",yylineno); }
         | jump_statement					{ printf("Line %d: statement → jump-statement\n",yylineno); }
         ;


compound_statement: L_CURLY_BRACKET block_item_list_opt R_CURLY_BRACKET	    { printf("Line %d: compound-statement → { block-item-list-opt }\n",yylineno); }
                  ;

block_item_list_opt: block_item_list		    { printf("Line %d: block-item-list-opt → block-item-list\n",yylineno); }
                   |						    { printf("Line %d: block-item-list-opt → epsilon\n",yylineno); }
                   ;

block_item_list: block_item						{ printf("Line %d: block-item-list → block-item\n",yylineno); }
               | block_item_list block_item		{ printf("Line %d: block-item-list → block-item-list block-item\n",yylineno); }
               ;

block_item: declaration						    { printf("Line %d: block-item → declaration\n",yylineno); }
          | statement						    { printf("Line %d: block-item → statement\n",yylineno); }
          ;

expression_statement: expression_opt SEMICOLON	{ printf("Line %d: expression-statement → expression-opt ;\n",yylineno); }
                    ;

expression_opt: expression		{ printf("Line %d: expression-opt → expression\n",yylineno); }
              |					{ printf("Line %d: expression-opt → epsilon\n",yylineno); }
              ;

selection_statement: IF L_PARENTHESIS expression R_PARENTHESIS statement				        { printf("Line %d: selection-statement → if ( expression ) statement\n",yylineno); }
                   | IF L_PARENTHESIS expression R_PARENTHESIS statement ELSE statement			{ printf("Line %d: selection-statement → if ( expression ) statement else statement\n",yylineno); }
                   ;

iteration_statement: FOR L_PARENTHESIS expression_opt SEMICOLON expression_opt SEMICOLON expression_opt R_PARENTHESIS statement		{ printf("Line %d: iteration-statement → for ( expression-opt ; expression-opt ; expression-opt ) statement\n",yylineno); }
                   | FOR L_PARENTHESIS declaration expression_opt SEMICOLON expression_opt R_PARENTHESIS statement        { printf("Line %d: declaration → for ( declaration ; expression-opt ; expression-opt ) statement\n",yylineno); }
                   ;


jump_statement: RETURN expression_opt SEMICOLON		        { printf("Line %d: jump-statement → return expression-opt ;\n",yylineno); }
              ;

// ===================================
// TRANSLATION UNIT
// ===================================
translation_unit: external_declaration					    { printf("Line %d: translation-unit → external-declaration\n",yylineno); }
                | translation_unit external_declaration	    { printf("Line %d: translation-unit → translation-unit external-declaration\n",yylineno); }
                ;

external_declaration: declaration						    { printf("Line %d: external-declaration → declaration\n",yylineno); } 
                    | function_definition				    { printf("Line %d: external-declaration → function-definition\n",yylineno); }
                    ;

function_definition: type_specifier function_declarator compound_statement
                   ;

function_declarator: IDENTIFIER L_PARENTHESIS { savedScope = currentScope; currentScope = 1; } parameter_list_opt R_PARENTHESIS
                        {
                            currentScope = savedScope; 
                            printf("Line %d: function-declarator → ( parameter-type-list )\n", yylineno);
                            insertSymbol($1, currentType, 0, SYMBOL_FUNCTION, 0);
                            printf("Function '%s' declared with type ", $1);
                            switch (currentType) {
                                case TYPE_VOID:  printf("void"); break;
                                case TYPE_CHAR:  printf("char"); break;
                                case TYPE_INT:   printf("int"); break;
                                case TYPE_FLOAT: printf("float"); break;
                                default:         printf("unknown"); break;
                            }
                            printf(" in global scope.\n");
                        }
                   ;

%%

void yyerror(char *s) {
    fprintf(stderr, "Error occurred! Line: %d, Error: \033[1m%s\033[0m, Unable to parse: %s\n", 
            yylineno, s, yytext);
    fprintf(stderr, "\033[1mParsing process terminated due to error.\033[0m\n");
}
