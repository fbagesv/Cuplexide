unit ConstantsCode;

{$mode ObjFPC}{$H+}

interface

const

  APP_NAME = 'Cuplexide';
  APP_VERSION = '1.0.0';

  DOMAINS_TABLE: array[0..3] of string = ('edu','com','cat','es');
  PROJECT_TYPE_TABLE: array[0..1] of string = ('Lexer','Parser');

  LOCK_NO_CONFIG  = 1;
  LOCK_NO_PROJECT = 2;
  LOCK_CONFIG_OK  = 3;     
  LOCK_PROJECT_ASSIGNED  = 4;

  PROJECT_IDE_PATH    = '.ide\';
  CUPLEX_SOURCE_PATH  = 'src\main\jlexcup\';
  TEST_FILES_PATH     = 'src\test\';
  JAVA_SOURCE_PATH    = 'src\main\java\';   // plus domain\user\
  CLASS_FILES_PATH    = 'bin\classes\';
  RESOURCE_FILES_PATH = 'src\main\resources\';

  LEXER_TYPE = 0; 
  PARSER_TYPE = 1;
  DEFAULT_TEST_EXT = '*.txt|*.csv';
  CLOSE_FILES: Boolean = True;
  NO_CLOSE_FILES: Boolean = False;
  RS_LANGUAGES = 'Set_1;DESCR' + LineEnding
                 + 'ca;Català (Catalan)'  + LineEnding
                 + 'en;English (English)' + LineEnding
                 + 'es;Español (Spanish)'
                 ;

  JLEX_FILE_TYPE = 1;  
  CUP_FILE_TYPE  = 2;
  JAVA_FILE_TYPE = 3;
  TEXT_FILE_TYPE = 4;

  JLEX_TEMPLATE = '/** Section 1. USER CODE SECTION */' + LineEnding
                  + '/* Implementation of utility classes or return types. This code is copied' + LineEnding
                  + '   directly into the resulting output file */' + LineEnding
                  + LineEnding
                  + '%%' + LineEnding
                  + LineEnding
                  + '/** Section 2. JLEX DIRECTIVES */' + LineEnding
                  + LineEnding
                  + '%{' + LineEnding
                  + '/* Internal Code to Lexical Analyzer Class: Java code to be copied into the' + LineEnding
                  + '   lexical analyzer class */' + LineEnding
                  + '%}' + LineEnding
                  + LineEnding
                  + '%init{' + LineEnding
                  + '/* Initialization Code for Lexical Analyzer Class: Java code to be copied into' + LineEnding
                  + '   the constructor for the lexical analyzer class */' + LineEnding
                  + '%init}' + LineEnding
                  + LineEnding
                  + '%initthrow{' + LineEnding
                  + '/* <exception[1]>[, <exception[2]>, ...] */' + LineEnding
                  + '/* Declaration of exceptions potentially thrown by code in %init directive */' + LineEnding
                  + '/* Java code will be copied into the declaration of the constructor */' + LineEnding
                  + '%initthrow}' + LineEnding
                  + LineEnding
                  + '%eof{' + LineEnding
                  + '/* Java code that will be executed at most once, and immediately after the' + LineEnding
                  + '   end-of-file is reached for the input file the lexical analyzer class is' + LineEnding
                  + '   processing */' + LineEnding
                  + '%eof}' + LineEnding
                  + LineEnding
                  + '%eofthrow{' + LineEnding
                  + '/* <exception[1]>[, <exception[2]>, ...] */' + LineEnding
                  + '/* Declaration of exceptions potentially thrown by code in %eof directive */' + LineEnding
                  + '%eofthrow}' + LineEnding
                  + LineEnding
                  + '%yylexthrow{' + LineEnding
                  + '/* <exception[1]>[, <exception[2]>, ...] */' + LineEnding
                  + '/* Declaration of exceptions potentially thrown by code by lexical actions */' + LineEnding
                  + '%yylexthrow}' + LineEnding
                  + LineEnding
                  + '%eofval{' + LineEnding
                  + '/* Especify the return value when the end-of-file is reached for the input' + LineEnding
                  + '   file the lexical analyzer class is processing */' + LineEnding
                  + '%eofval}' + LineEnding
                  + LineEnding
                  + '/* Directives:' + LineEnding
                  + '%char, %line, %class <name>, %function <name>' + LineEnding
                  + ', %type <name>, %integer, %intwrap, %yyeof, %notunix' + LineEnding
                  + ', %full, %unicode' + LineEnding
                  + ', %implements <classname>, %public' + LineEnding
                  + '*/' + LineEnding
                  + LineEnding
                  + '/* Lexical state declarations */' + LineEnding
                  + '/* <state[0][, state[1], state[2], ...]> */' + LineEnding
                  + LineEnding
                  + '/* Macro definitions */' + LineEnding
                  + '/* <macroName> = definition */' + LineEnding
                  + LineEnding
                  + '%%' + LineEnding
                  + '/** Section 3. RULES OF LEXICAL ANALYSIS */' + LineEnding
                  + LineEnding
                  + '/* regularExpression { <actions> }' + LineEnding
                  ;
  CUP_TEMPLATE =  '/* * Package and Import Specifications */' + LineEnding
                  + 'package <<name>>;' + LineEnding
                  + 'import java_cup.runtime.*;' + LineEnding
                  + 'import <<package_name.class_name>>;' + LineEnding
                  + 'import <<package_name.*>>;' + LineEnding
                  + LineEnding
                  + '/* * User Code Components */' + LineEnding
                  + LineEnding
                  + '/* Code to be included as part of the generated parser */' + LineEnding
                  + 'action code {: <<yourCode>> :};' + LineEnding
                  + 'parser code {: <<yourCode>> :};' + LineEnding
                  + LineEnding
                  + '/* Preliminaries to set up and use the scanner. */' + LineEnding
                  + 'init with {: <<yourCode>> :};' + LineEnding
                  + 'scan with {: <<yourCode>> :};' + LineEnding
                  + LineEnding
                  + '/* * Symbol Lists */' + LineEnding
                  + LineEnding
                  + '/* Terminals (tokens returned by the scanner). */' + LineEnding
                  + 'terminal  <<classname>>   <<symbol list>>;' + LineEnding     
                  + LineEnding
                  + '/* Non terminals */' + LineEnding
                  + 'non terminal <<classname>>   <<symbol list>>;' + LineEnding
                  + LineEnding
                  + '/* * Precedence and Associativity declarations */' + LineEnding
                  + 'precedence left <<terminal list>>;' + LineEnding
                  + 'precedence right <<terminal list>>;' + LineEnding
                  + 'precedence nonassoc <<terminal list>>;' + LineEnding
                  + LineEnding
                  + '/* * The grammar */' + LineEnding
                  + 'start with <<non-terminal>>;' + LineEnding
                  + '<<grammar>>' + LineEnding
                  ;
JAVA_TEMPLATE = 'import java.util.*;'+ LineEnding 
                  + LineEnding
                  + '/* Sample class */'+ LineEnding
                  + 'public class Sample {'+ LineEnding
                  + '  public static void main(String[] args) {'+ LineEnding
                  + '    int i = 0;'+ LineEnding
                  + '    for(i = 0; i < 10; i++)'+ LineEnding
                  + '      System.out.println("Hello world");'+ LineEnding
                  + '  }'+ LineEnding
                  + '};'
                  ;
TEXT_TEMPLATE = 'To be, or not to be: that is the question:' + LineEnding
                  + 'Whether ''tis nobler in the mind to suffer' + LineEnding
                  + 'The slings and arrows of outrageous fortune,' + LineEnding
                  + 'Or to take arms against a sea of troubles,' + LineEnding
                  + 'And by opposing end them? To die: to sleep;' + LineEnding
                  + 'No more; and by a sleep to say we end' + LineEnding
                  + 'The heart-ache and the thousand natural shocks' + LineEnding
                  + 'That flesh is heir to, ''tis a consummation' + LineEnding
                  + 'Devoutly to be wish''d. To die, to sleep;' + LineEnding
                  + 'To sleep: perchance to dream: ay, there''s the rub;'
                  ;

resourcestring

  APP_DESCRIPTION = 'A simple IDE for generating compilers' + LineEnding + 'using JLex and CUP';

  CLASS_FILES                     = 'Class files';
  COMPILER_FILES                  = 'Compiler Files';
  JAVA_FILES                      = 'java Files';
  JLEX_AND_CUP_FILES              = 'JLex & CUP Files';
  RESOURCES                       = 'Resources';
  RS_ABOUT_MENU                   = '&About';
  RS_ADD_JAVA_FILE                = 'Add java file';
  RS_ADD_RESOURCE                 = 'Add Resource';
  RS_ADD_TEST_FILE                = 'Add test file';
  RS_ADDED_TO_PRJ                 = ': added to project.';
  RS_ASK_CREATE_COMPILER          = 'Create compiler?';
  RS_CANCEL                       = 'Cancel';
  RS_CANCELLED_BY_USER            = 'Cancelled by user';
  RS_CANT_OPEN_RES                = 'The file can''t be opened. Test the associated aplication.';
  RS_CHANGE_NAME                  = 'Change the name or open it using the "Open Project" menu.';
  RS_CLASS_FILE                   = 'Class file';
  RS_CLASS_FILES_CREATED          = 'Class files created';
  RS_CLOSE                        = 'Close';
  RS_CLOSE_PROJECT                = 'Close Project';
  RS_CLOSING_PRJ                  = 'Closing project';
  RS_COMPLETE_OR_CANCEL           = 'Please complete it or cancel the form.';
  RS_CONFIG_CHG_SAVED             = 'Configuration changed and saved.';
  RS_CONFIGURE_IDE                = 'Configure IDE';
  RS_CREATE_AND_EXIT              = 'Create project and Exit';
  RS_CREATE_COMPILER              = 'Create compiler';
  RS_CREATED                      = 'Created';
  RS_CREATING_CLASS_DIR           = 'Creating class directory.';
  RS_CREATING_CLASS_FILES         = 'Creating class files...';
  RS_CREATING_COMPILER            = 'Creating compiler ...';
  RS_CREATING_JAVA                = 'Creating new java file.';
  RS_CREATING_JAVA_DIR            = 'Creating java directory.';
  RS_CREATING_LEXER_CODE          = 'Creating lexer java code.';
  RS_CREATING_PARSER_CODE         = 'Creating parser java code.';
  RS_CREATING_PRJ                 = 'Creating project';
  RS_CREATING_TEST_FILE           = 'Creating new test file.';
  RS_CUP_FILENAME                 = 'CUP source file name (.cup)';
  RS_DELETE                       = 'Delete';
  RS_DELETED                      = 'deleted';
  RS_DELETING_CLASS_FILES         = 'Deleting class files.';
  RS_DELETING_JAVA                = 'Deleting java files.';
  RS_DELETING_FILE                = 'Deleting file ...';
  RS_EDIT                         = 'Edit';
  RS_EDIT_PROJECT                 = 'Edit Project';
  RS_ERROR_CREATE_FILE            = 'Error creating file';
  RS_ERROR_CREATING_CLASSES       = 'Error creating class files.';
  RS_ERROR_CREATING_LEXER         = 'Error creating lexer.';
  RS_EXECUTABLE                   = 'Executable';
  RS_EXECUTE                      = 'Execute';           
  RS_EXECUTING                    = 'Executing...';
  RS_EXIT                         = 'Exit';
  RS_EXIT_NO_SAVE                 = 'Exit without save';
  RS_FILE_IS_IN_DIR               = 'Selected file is in project, yet!!';
  RS_FILE_IS_OPEN_YET             = 'File is already open';
  RS_FILE_MENU                    = '&File';
  RS_FILE_NOT_EXISTS              = 'File doesn''t exist.';
  RS_FIND                         = 'Find';
  RS_IDE_HELLO                    = 'Wellcome';
  RS_IDE_LOADED                   = 'IDE configuration loaded.';
  RS_IDE_READY                    = 'IDE ready...';
  RS_IGNORE_TESTFILE_EXT          = 'On running, ignore test file extension';
  RS_INFO_NEEDED                  = 'All requested information must be provided.' ;
  RS_INFO_RENAME_ACTIONS          = 'Parser actions class will be renamed as parser_actions';
  RS_INVALID_FILE                 = 'Invalid file selected.';
  RS_JAVA_ADDED                   = 'Java file added to project.';
  RS_JAVA_FILE_DUP                = 'Java file selected is in project resources, yet!';
  RS_JAVA_NO_COPY                 = 'Unable to copy java file ';
  RS_JLEX_FILENAME                = 'JLex source file name (.lex)';
  RS_LEXER_CREATED                = 'Lexer Created';
  RS_LEXER_RENAMED                = 'Renamed file Lexer.java';
  RS_MENU_LOADED                  = 'IDE menus repainted.';
  RS_MSG_CONFIRM_CLOSE_PROJECT    = 'Close project?';
  RS_MSG_CONFIRM_EXIT             = 'Close Cuplexide?';
  RS_MSG_CONFIRM_SAVE             = 'Save change to file?';
  RS_MSG_CONFIRM_SAVE_PROJECT     = 'Save change to project?';
  RS_MSG_REQUEST_CONFIG_IDE       = 'Complete IDE configuration, please.';
  RS_MSG_TITLE                    = 'Cuplexide';          
  RS_NEW_JAVA_FILE_NAME           = 'java file to create:';
  RS_NEW_EMPTY_PROJECT            = 'New Empty Project';
  RS_NEW_JAVA_FILE                = 'New java file';
  RS_NEW_PROJECT                  = 'New Project';
  RS_NEW_TEST_FILE                = 'New test file';
  RS_NO_CLASS_FILES               = 'Not class files found. Compile your project.';
  RS_NO_TEST_FILES                = 'Not test files found. Load a test file to run.';
  RS_NOT_DEFINED                  = 'Not defined.';
  RS_NOT_IN_CLASSPATH             = ' not found or not accessible via the path/classpath. Check the input or the system environment.';
  RS_OPEN_PROJECT                 = 'Open Project';
  RS_OUTPUT                       = 'Output';
  RS_PARAMETERS                   = 'Parameters';
  RS_PROJECT_CLOSED               = 'Project closed';
  RS_PROJECT_CREATED              = 'Project created';
  RS_PROJECT_EXISTS               = 'A project with the specified name already exists.';
  RS_PROJECT_MENU                 = '&Project';
  RS_PROJECT_NAME                 = 'Project Name';
  RS_PROJECT_OPENED               = 'Project opened';
  RS_PROJECT_ROOT                 = 'This project root path';
  RS_PROJECT_TYPE                 = 'Project Type';
  RS_PROJECT_VALIDATED            = 'Project data validated';
  RS_RECENT_PRJ_OPENED            = 'Recent project opened ';
  RS_REDO                         = 'ReDo';
  RS_RENAME_LEXER                 = 'Rename lexer';
  RS_RENAME_LEXER_TO              = 'Rename lexer to ';
  RS_RENAME_PARSER_ACTIONS        = 'Rename parser actions file';
  RS_REOPEN_PROJECT               = 'Reopen Project';
  RS_REPLACE                      = 'Replace';
  RS_REPLACE_ALL                  = 'Replace all';
  RS_REPORT_PROJECT               = 'Report project data';
  RS_SAVE                         = 'Save';
  RS_SAVE_AND_EXIT                = 'Save and Exit';
  RS_SEARCH                       = 'Search';
  RS_SELECT_CONTINUE              = 'Select and continue';
  RS_SELECT_CUP                   = 'Select CUP class file: parser.class';
  RS_SELECT_JAVA_CLASS            = 'Select java exe file: java.class';
  RS_SELECT_JAVA_FILE             = 'Select java file';
  RS_SELECT_JAVAC                 = 'Select javac exe file: javac.exe';
  RS_SELECT_JLEX_MAIN             = 'Select JLex class file: Main.class';
  RS_SELECT_PRJ_ROOT              = 'Select the projects root directory';
  RS_SELECT_PROJECT_FILE          = 'Select project file';
  RS_SELECT_RESOURCE_FILE         = 'Select resource file';
  RS_SELECT_TEST_FILE             = 'Select test file';
  RS_SELECTING_JAVA_FILES         = 'Selecting java files to add.';
  RS_SELECTING_PROJECT            = 'Selecting saved project';
  RS_SELECTING_SOURCE_FILE        = 'Selecting resource file to add.';
  RS_SELECTING_TEST_FILES         = 'Selecting test files to add.';
  RS_TEST                         = 'Test';
  RS_TEST_FILE                    = 'Test file';
  RS_TEST_FILE_DUP                = 'Test file selected is in project resources, yet!';
  RS_TEST_FINISHED                = 'Test finished';
  RS_TESTING_COMPILER             = 'Testing compiler.';
  RS_TEXT_FOUND                   = 'Found';
  RS_TEXT_NOT_FOUND               = 'Text not found';
  RS_TEXT_TO_FIND                 = 'Text to find:';
  RS_TITLE_CONFIG_IDE             = 'Cuplexide Configuration';
  RS_TITLE_CONFIG_PRJ             = 'Project Configuration';
  RS_TITLE_NEW_PRJ                = 'New Cuplexide Project';
  RS_TOOLS_MENU                   = '&Tools';
  RS_UNABLE_COPY_FILE             = 'Unable to copy file ';
  RS_UNABLE_CREATE_DIR            = 'Unable to create directory';
  RS_UNDO                         = 'UnDo';
  RS_VIEW_DOC                     = 'View document';
  RS_YOU                          = 'You';
  RS_YOUR_CUP_PATH                = 'CUP path';
  RS_YOUR_DOMAIN                  = 'Your domain';
  RS_YOUR_JAVA_PATH               = 'Java path';
  RS_YOUR_JAVAC_PATH              = 'Javac path';
  RS_YOUR_JAVAHOME                = 'Your system %JAVA_HOME%';
  RS_YOUR_JLEX_PATH               = 'JLex path';
  RS_YOUR_LANGUAGE                = 'Your language';
  RS_YOUR_NAME                    = 'Your name';
  RS_YOUR_ROOT                    = 'Your projects root path';
  TEST_FILES                      = 'Test Files';
  USER_FILES                      = 'User Files';
  YES                             = 'Yes';
  RS_EDITING_PROJECT              = 'Editing project';

implementation

end.
