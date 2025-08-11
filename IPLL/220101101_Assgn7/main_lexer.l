%{
    #include "parser.tab.h"
    #include <ctype.h>
    #include <stdlib.h>
    #include <string.h>
%}

%option yylineno

DIGIT                           [0-9]
ID_NON_DIGIT                    [a-zA-Z_]
NON_ZERO_DIGIT                  [1-9]
IDENTIFIER                      {ID_NON_DIGIT}({DIGIT}|{ID_NON_DIGIT})*
SIGN                            [+-]
DIGIT_SEQUENCE                  {DIGIT}+
INTEGER_CONSTANT                {NON_ZERO_DIGIT}{DIGIT}*|[0]
EXPONENT_PART                   [eE]{SIGN}?{DIGIT_SEQUENCE}      
FRACTIONAL_CONSTANT             ({DIGIT_SEQUENCE}?\.{DIGIT_SEQUENCE})|({DIGIT_SEQUENCE}\.)
FLOAT_CONSTANT                  ({FRACTIONAL_CONSTANT}{EXPONENT_PART}?|{DIGIT_SEQUENCE}{EXPONENT_PART})

ESCAPE_SEQUENCE                 "\\'"|"\\""|"\\?"|"\\\"|"\\a"|"\\t"|"\\b"|"\\f"|"\\n"|"\\r"|"\\v"
C_CHAR                          [^\'\n\\]|{ESCAPE_SEQUENCE}
C_CHAR_SEQUENCE                 {C_CHAR}+
CHARACTER_CONSTANT              \'{C_CHAR_SEQUENCE}\'
S_CHAR                          [^\"\n\\]|{ESCAPE_SEQUENCE}
S_CHAR_SEQUENCE                 {S_CHAR}+
STRING_LITERAL                  \"{S_CHAR_SEQUENCE}?\" 
SINGLE_COMMENT_STARTED          "//"
MULTILINE_STARTED               "/*"
MULTILINE_END                   "*/"
WS                              [ \n\t]
%x SINGLE_LINE_COMMENT
%x MULTIPLE_LINE_COMMENT

%%

"const"                         { return CONST; }
"char"                          { return CHAR; }
"else"                          { return ELSE; }
"for"                           { return FOR; }
"if"                            { return IF; }
"integer"                       { return INT; }
"return"                        { return RETURN; }
"float"                         { return FLOAT; }
"void"                          { return VOID; }
"begin"                         { return L_CURLY_BRACKET; }
"end"                           { return R_CURLY_BRACKET; }

{IDENTIFIER} {
                    /* Duplicate the lexeme for semantic value */
                    yylval.string_ptr = strdup(yytext);
                    return IDENTIFIER;
                }
{INTEGER_CONSTANT} {
                    yylval.integer = atoi(yytext);
                    return INTEGER_CONSTANT;
                }
{CHARACTER_CONSTANT} {
                    /* A simple conversion: take the first character inside the quotes */
                    yylval.character = yytext[1];
                    return CHARACTER_CONSTANT;
                }
{STRING_LITERAL} {
                    yylval.string_ptr = strdup(yytext);
                    return STRING_LITERAL;
                }
{FLOAT_CONSTANT} {
                    yylval.decimal = atof(yytext);
                    return FLOAT_CONSTANT;
                }

"["                             { return L_SQUARE_BRACKET; }
"]"                             { return R_SQUARE_BRACKET; }
"("                             { return L_PARENTHESIS; }
")"                             { return R_PARENTHESIS; }
"<="                            { return LESS_THAN_EQUAL; }
">="                            { return GREATER_THAN_EQUAL; }
"->"                            { return ARROW; }
"*"                             { return MULTIPLY; }
"+"                             { return ADD; }
"-"                             { return SUBTRACT; }
"/"                             { return DIVIDE; }
"%"                             { return MODULO; }
"<"                             { return LESS_THAN; }
">"                             { return GREATER_THAN; }
"=="                            { return EQUAL; }
"!="                            { return NOT_EQUAL; }
"&&"                            { return LOGICAL_AND; }
"||"                            { return LOGICAL_OR; }
"?"                             { return QUESTION_MARK; }
":"                             { return COLON; }
";"                             { return SEMICOLON; }
"&"				                { return ADDRESS; }
"!"				                { return NOT; }
"="                             { return ASSIGN; }
","                             { return COMMA; }
"++"                            { return POST_INCREMENT; }
"--"                            { return POST_DECREMENT; }

{SINGLE_COMMENT_STARTED}          { BEGIN(SINGLE_LINE_COMMENT); }
<SINGLE_LINE_COMMENT>.            { /* skip single-line comment characters */ }
<SINGLE_LINE_COMMENT>"\n"         { BEGIN(INITIAL); }
{MULTILINE_STARTED}              { BEGIN(MULTIPLE_LINE_COMMENT); }
<MULTIPLE_LINE_COMMENT>.         { /* skip multiline comment characters */ }
<MULTIPLE_LINE_COMMENT>"\n"      { /* allow newlines in multiline comment */ }
<MULTIPLE_LINE_COMMENT>{MULTILINE_END} { BEGIN(INITIAL); }
{WS}                            { /* ignore whitespace */ }

%%
