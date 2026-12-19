# W-Lang

A compiler front end (Parser + Type Checking) for the language W-Lang. Has syntax similar to C.

## Overview

W-Lang is a simple, statically typed C-like language. This repository contains the compiler front 
end for the language. This compiler normalizes whitespace, parsers the inputs, forms into an 
Abstract Syntax Tree, does type checking, and then runs your program. The compiler does substantial 
error checking and provides reason of error. 

## Supported Syntax

### Supported Types
 - Integer
 - Boolean
 - String

### Order Of Operations \(Highest to Lowest\)
- \(\)
- unary minus, !
- *, /
- +, -
- <=, >=, <, >
- ==. !=
- &&, ||
  
### Supported Expressions
 - expression: an value, var or one of the following
 - Addition: expression + expression
 - Subtraction: expression - expression
 - Multiplication: expression * expression
 - Integer Division: expression / expression
 - And: expression && expression
 - Or: expression || expression
 - Not: ! expression
 - Equals: expression == expression
 - Not Equals: expression != expression
 - Greater Than: expression > expression
 - Less Than: expression < expression
 - Greater Than or Equals: expression >= expression
 - Less Than or Equals: expression <= expression

### Expressions Typing
 - Addition: Int + Int
 - Subtraction: Int - Int
 - Multiplication: Int * Int
 - Integer Division: Int / Int
 - And: Bool && Bool
 - Or: Bool || Bool
 - Not: ! Bool
 - Equals: Int/Bool == Int/Bool
 - Not Equals: Int/Bool != Int/Bool
 - Greater Than: Int > Int
 - Less Than: Int < Int
 - Greater Than or Equals: Int >= Int
 - Less Than or Equals: Int <= Int

### Statements
- Note: Identifier can only letters
- Variable Declaration: var `identifier` = `expression`;
- If Statements: if \(`condition`\)  \{`set of statements`\}
- If Else Statements: if \(`condition`\)  \{`set of statements`\} else \{`set of statements`\}
- While Statement: while(condition) \{`set of statements`\}
- Local Scope: \{`set of statements`\}
- Variable Assignment: `identifier` = `expression`;
- Print: print `expression`;
- Empty: ;

### Function
- Declaration: func `function name`\(`parameters`\) \{`set of statements`\}
- parameters separated by "," can be empty
- Call: `function name`\(`arguments`\)
- arguments are expression separated by ","
- count of parameters must equal expression

## To Be Supported
- Return statements
  
## Building

- save your W-Lang program with the extension *.w
-`make compile` will return compiler frontend as the object ./w
- `make clean` to remove temporary files
- to run execute the command `./w your_program_name.w`
- add the flag "-d" to enable debug menu which prints out the AST

## Examples
- For examples checkout the `function_tests/*.w` folder for numerous examples programs
- or checkout `templates/fib.temp` for the templated version for the language.

## Testing
- 158 test cases were written and passed successfully
- The test cases covered both successful compilation of W-Lang and error prone compilation
- The test cases include edge and corner cases
- To run the test cases, run `make run_test` for a demonstrative test

## Acknowledgement 
Thanks to Dr. Dylan Shell and Dr. Jaakko Järvi for initial project scaffolding
