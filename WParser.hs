module WParser ( parse,
                 wprogram ) where

    import Data.Char
    import W

    import Control.Applicative (Applicative(..))
    import Control.Monad (liftM, ap)
    
    -----------------------------
    -- This is the main parser --
    -----------------------------
    wprogram = whitespace >> many stmt >>= \ss -> return (Block (ss))-- ++[DebugMEM]))
    -- a program is a sequence of statements; the parser returns them
    -- as a single block-statement

    -- only two of the statement types above are supported, the rest are undefined.
    -- please implement them
    stmt, varDeclStmt, assignStmt, ifStmt, whileStmt, blockStmt, emptyStmt, printStmt, function :: Parser WStmt
    stmt = varDeclStmt +++ assignStmt +++ ifStmt +++ whileStmt +++ 
           blockStmt +++ emptyStmt +++ printStmt +++ function +++ call
           -- +++ function +++ get

    emptyStmt = 
      symbol ";" >>
      return Empty
  
    printStmt = 
      keyword "print" >>
      expr >>= \e ->
      symbol ";" >>
      return (Print e)

    varDeclStmt =   keyword "var" >>
                    identifier >>= \e ->
                    symbol "=" >>
                    expr >>= \f ->
                    symbol ";" >>
                    return (VarDecl e f)

    assignStmt = identifier >>= \e ->
                 symbol "=" >>
                 expr >>= \f ->
                 symbol ";" >>
                 return (Assign e f)
                
    ifStmt = keyword "if" >>
             parens expr >>= \cond ->
             blockStmt >>= \stmt_1 ->
             (keyword "else" >>
             blockStmt >>= \stmt_2 ->
             return (If cond stmt_1 stmt_2))+++ return (If cond stmt_1 Empty)
             
    whileStmt = keyword "while" >>
                parens expr >>= \cond ->
                blockStmt >>= \blk ->
                return (While cond blk)
    
    blockStmt = symbol "{">>
                many stmt >>= \blks ->
                symbol "}">> return (Block blks)

    function =  keyword "func" >>
                identifier >>= \name -> 
                parens param >>= \prms ->
                blockStmt >>= \blk ->
                return (Function name prms blk)

    call =  identifier >>= \name -> 
            parens arg >>= \arguments ->
            symbol ";" >>
            return (Call name arguments)

    -- the only kind of expression supported for now is stringLiterals
    -- implement the full expression language of W
    expr, stringLiteral, boolean, numeric, varMem :: Parser WExp
    expr = nine +++ stringLiteral

    -- stringLiterals can contain \n characters
    stringChar :: Parser Char
    stringChar = (char '\\' >> char 'n' >> return '\n') 
                 +++ sat (/= '"')
    stringLiteral = char ('"') >>
                    many stringChar >>= \s ->
                    char ('"') >>
                    whitespace >>
                    return (Val (VString s))
    boolean = (keyword "true" >> return (Val (VBool True))) +++
              (keyword "false" >> return (Val (VBool False)))
    numeric = (symbol "-" >> nat >>= \a -> (return (Val (VInt (-a))))) +++
              (nat >>= \a -> (return (Val (VInt a))))
    varMem = identifier >>= \e -> return (Var e)

    sign :: Num a => String -> a -> a
    sign "-"  a = -a
    sign _    a = a
    toOp :: String -> WExp -> WExp -> WExp
    toOp "+" = Plus
    toOp "-" = Minus
    toOp "*" = Multiplies
    toOp "/" = Divides
    toOp ">=" = GreaterOrEqual
    toOp "==" = Equals
    toOp "!=" = NotEqual
    toOp "<=" = LessOrEqual
    toOp "<" = Less
    toOp ">" = Greater
    toOp "&&" = And
    toOp "||" = Or
    
    nine,eight,seven, six, five, four, three, two, one :: Parser WExp
    nine  = eight >>= nineP
    eight = seven >>= eightP
    seven = six   >>= sevenP
    six   = five  >>= sixP
    five  = four  >>= fiveP
    four  = three >>= fourP
    three = (symbol "!" >> three >>= \right -> return (Not right)) +++ two
    two   = (parens nine) +++ one
    one   = numeric +++ boolean +++ varMem

    nineP, eightP, sevenP, sixP, fiveP, fourP :: WExp -> Parser WExp
    nineP  left = (symbol "||" >>
                  eight >>= \right ->
                  nineP (Or left right))
                  +++ return left
    eightP left = (symbol "&&" >>
                  seven >>= \right ->
                  eightP (And left right))
                  +++ return left
    sevenP left = ((symbol "==" +++ symbol "!=") >>=
                  \s -> six >>= \right ->
                  sevenP ((toOp s) left right))
                  +++ return left
    sixP   left = ((symbol "<=" +++ symbol ">=" +++ symbol ">" +++ symbol "<") >>=
                  \s -> five >>= \right ->
                  sixP ((toOp s) left right))
                  +++ return left
    fiveP  left = ((symbol "+" +++ symbol "-") >>=
                  \s -> four >>= \right ->
                  fiveP ((toOp s) left right))
                  +++ return left
    fourP  left = ((symbol "*" +++ symbol "/") >>=
                  \s -> three >>= \right ->
                  fourP ((toOp s) left right))
                  +++ return left

    ----------------------
    -- Parser utilities --
    ----------------------

    keywords = words "var if else while func"
    isKeyword s = s `elem` keywords

    keyword s = 
      identifier >>= \s' ->
      if s' == s then return s else failure     
       
    newtype Parser a = P (String -> [(a, String)])
    
    parse :: Parser a -> String -> [(a, String)]
    parse (P p) inp = p inp
    
    instance Functor Parser where
        fmap = liftM
     
    instance Applicative Parser where
        pure  v = P $ \inp -> [(v, inp)]
        (<*>) = ap
    
    instance Monad Parser where
        -- return :: a -> Parser a
        return = pure
                 
        -- (>>=) :: Parser a -> (a -> Parser b) -> Parser b
        p >>= q = P $ \inp -> case parse p inp of 
                                [] -> []
                                [(v, inp')] -> let q' = q v in parse q' inp'
    
    failure :: Parser a
    failure = P $ \_ -> []
    
    item :: Parser Char 
    item = P $ \inp -> case inp of 
                         (x:xs) -> [(x, xs)]
                         [] -> []
    
    -- Parse with p or q
    (+++) :: Parser a -> Parser a -> Parser a
    p +++ q = P $ \inp -> case parse p inp of 
                              [] -> parse q inp
                              [(v, inp')] -> [(v, inp')]
    
    
    -- Simple helper parsers
    sat :: (Char -> Bool) -> Parser Char
    sat pred = item >>= \c ->
               if pred c then return c else failure
    
    digit, letter, alphanum :: Parser Char
    digit = sat isDigit
    letter = sat isAlpha
    alphanum = sat isAlphaNum
    
    char :: Char -> Parser Char
    char x = sat (== x)
    
    string = sequence . map char 
    
    many1 :: Parser a -> Parser [a]
    many1 p = p >>= \v ->
              many p >>= \vs ->
              return (v:vs)
    
    many :: Parser a -> Parser [a]
    many p = many1 p +++ return []
    
    -- Useful building blocks
    nat :: Parser Int
    nat = many1 digit >>= \s ->
          whitespace >>
          return (read s)
    
    identifier :: Parser String
    identifier = letter >>= \s ->
                 many alphanum >>= \ss ->
                 whitespace >>
                 return (s:ss)

    view = many (sat isAscii) >>= \s -> return s
    
    whitespace :: Parser ()
    whitespace = many (sat isSpace) >> comment
    
    symbol s = 
        string s >>= \s' ->
        whitespace >>
        return s'    
    
    comment = ( string "//" >>
                many (sat (/= '\n')) >>
                whitespace ) +++ return ()
    
    ign = (
            many (sat (/= '\n')) >>
            whitespace ) +++ return ()

    params = many (sat (/= ')')) >>= \params -> 
            return ( [(VString params)])

    param = (identifier >>= \str ->
            symbol "," >>= \_ ->
            param >>=  \prm ->
            return ((VString str):prm)) +++
            (identifier >>= \str -> return ([VString str])) +++ return []

    arg = (expr >>= \val ->
            symbol "," >>= \_ ->
            arg >>=  \args ->
            return ( val:args)) +++
            (expr >>= \val -> return ([val])) +++ return []
    
    parens p = 
        symbol "(" >> 
        p >>= \res ->
        symbol ")" >>
        return res

