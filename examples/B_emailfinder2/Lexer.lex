import java.io.*;
import java.util.*;

%%

%{
/*
This is an example of using Cuplexide to generate a lexical analyzer (scanner)
that searches for and reports email addresses within a file —the name of which
is provided as a parameter when calling the program— using an auxiliary Java
class (TestEmails.java).
It uses:
- Lexer.lex
- TestEmail.java
Test it with:
- TestFile.txt
*/
public static void main (String argv [])
throws java.io.IOException {
  String fInName = null;
  String email = null;
  String tkToken = null;

  if (argv.length ==0 || argv.length > 2) {
    System.out.println ("Usage:");
    System.out.println ("\tjava FindEmail inputfilename.txt");
    System.out.println ("\tjava FindEmail -emailtofind inputfilename.txt");
    return;   }
  else if (argv.length == 1) {
    fInName = argv[0];    }
  else if (argv.length == 2) {
    email = argv[0];
    fInName = argv[1];
    if (email.charAt(0) != '-') {
      System.out.println ("Usage:");
      System.out.println ("\tjava FindEmail inputfilename.txt");
      System.out.println ("\tjava FindEmail -emailtofind inputfilename.txt");
      return;       }
    else {
      email = email.substring(1); }
  }
  // Create lexical analyzer
  FileInputStream inputFile = new FileInputStream( fInName );
  FindEmail yy = new FindEmail( inputFile );
  //Scan
  while ( (tkToken=yy.yylex()) != null ) {
    if ( email == null ) {
      System.out.println("Found email: " + tkToken ); }
    else if ( TestEmails.compare(email, tkToken) ) {
      System.out.println ("Found: " + tkToken);  }
  }
}
%}

%full
%line
%ignorecase
%type String
%class FindEmail

%%
[\n\r\t ]+ { /*ignore*/}
[A-Z0-9]+(\.[A-Z0-9]+)*\@[A-Z0-9]+\.[A-Z][A-Z][A-Z]
                    {  return yytext() ; }           
. { /*ignore*/}



