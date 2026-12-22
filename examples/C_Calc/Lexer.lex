import java.io.*;
import java.lang.*;
import java_cup.runtime.Symbol;

%%

%ignorecase
%class Lexer
%full
%line
%cup

%%

"#".*       { /* Ignore comments */ }
[\r\n\t ]   { /* Ignore spaces   */ }
"+"         { return new Symbol( sym.SUM ); }
"-"         { return new Symbol( sym.MINUS ); }
"*"         { return new Symbol( sym.TIMES ); }
"/"         { return new Symbol( sym.DIV ); }
"("         { return new Symbol( sym.OPEN_PAREN ); }
")"         { return new Symbol( sym.CLOSE_PAREN ); }
[0-9]+      { return new Symbol( sym.INTEGER, Integer.valueOf(yytext()) ); } 
"="         { return new Symbol( sym.ASSIGN ); }
.           { /* Ignore errors   */ }

