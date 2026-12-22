import java.io.*;
import java.util.*;

%%

%{
/*
This is an example of using Cuplexide to generate a lexical analyzer
(scanner) that searches for and reports email addresses within a file,
the name of which is provided as a parameter when calling the program.
It uses:
- Lexer.lex
- TestFile.txt
*/

public static void main (String argv [])
throws java.io.IOException {
	String fInName = null;

	if (argv.length != 1) {
		System.out.println ("Usage:");
		System.out.println ("\tjava FindEmails inputfilename.txt");
		return;
	} else if (argv.length == 1) {
		fInName = argv[0];
	}
	// Create lexical analyzer
	FileInputStream inputFile = new FileInputStream( fInName );
	FindEmails yy = new FindEmails( inputFile );
	//Scan
	while ( yy.yylex() != -1 );
}

%}

%full
%line
%ignorecase
%integer

%class FindEmails


%%
[\n\r]+             { /*ignore*/ }
[\t ]+              { /*ignore*/ }
[A-Z0-9_]+(\.[A-Z0-9_]+)*\@[A-Z0-9_]+\.[A-Z][A-Z][A-Z]
                    { System.out.println("Found email: " + yytext() );   }
.                   { /*ignore*/}

