module W ( WValue(..), 
           WExp(..), 
           WStmt(..), 
           exec, 
           eval) where

    data WValue = VInt Int 
                | VBool Bool 
                | VString String
                | VMarker
                | FunctionHeader [WValue] WStmt
                  --deriving Eq
    instance Eq WValue where
        VInt a              == VInt b              = a == b
        VBool a             == VBool b             = a == b
        VString a           == VString b           = a == b
        VMarker             == VMarker             = True
        FunctionHeader _ _ == FunctionHeader _ _ = error "Eq WValue: cannot compare FunctionHeader"
        _                   == _                   = False
    instance Show WValue where
        show (VInt i) = show i
        show (VBool b) = show b
        show (VString s) = s
        show (VMarker) = "_"
        show (FunctionHeader pram stat) = "\nParameter: " ++ show pram ++"\n" ++ "Block: " ++show stat ++ "\n"

    data WExp = Val WValue
                
              | Var String
                
              | Plus WExp WExp
              | Minus WExp WExp
              | Multiplies WExp WExp
              | Divides WExp WExp
                
              | Equals WExp WExp
              | NotEqual WExp WExp
              | Less WExp WExp
              | Greater WExp WExp
              | LessOrEqual WExp WExp
              | GreaterOrEqual WExp WExp
    
              | And WExp WExp
              | Or WExp WExp
              | Not WExp
                deriving Show

    data WStmt = Empty 
               | VarDecl String WExp
               | Assign String WExp
               | If WExp WStmt WStmt
               | While WExp WStmt
               | Block [WStmt]
               | Print WExp
               | Function String [WValue] WStmt
               | Call String [WExp]
               | DebugMEM
                 deriving Show

    -- some useful helper functions
    asInt (VInt v) = v
    asInt x = error $ "Expected a number, got " ++ show x
    
    asBool (VBool v) = v
    asBool x = error $ "Expected a boolean, got " ++ show x

    ----------
    -- eval --
    ----------
    type Memory = [(String, WValue)] 
    
    marker = ("|", VMarker)
    isMarker (x, _) = x == "|"
    
    eval :: WExp -> Memory -> WValue
    
    eval (Val v) _ = v
    
    eval (Var s) m =
      case lookup s m of
        Nothing -> error $ "Unknown variable " ++ s ++ " in memory " ++ show m ++ show "\n"
        Just v -> v
    
    eval (Plus e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VInt $ asInt e1' + asInt e2'
    
    eval (Minus e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VInt $ asInt e1' - asInt e2'
    
    eval (Multiplies e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VInt $ asInt e1' * asInt e2'
    
    eval (Divides e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VInt $ asInt e1' `div` asInt e2'
    
    eval (Equals e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VBool $ e1' == e2'
    
    eval (NotEqual e1 e2) m = VBool $ not $ asBool $ eval (Equals e1 e2) m
    
    eval (Less e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VBool $ asInt e1' < asInt e2'
    
    eval (LessOrEqual e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VBool $ asInt e1' <= asInt e2'
    
    eval (Greater e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VBool $ asInt e1' > asInt e2'
    
    eval (GreaterOrEqual e1 e2) m =
      let e1' = eval e1 m
          e2' = eval e2 m
      in
       VBool $ asInt e1' >= asInt e2'
    
    eval (And e1 e2) m | not (asBool (eval e1 m)) = VBool False
                       | otherwise = VBool (asBool (eval e2 m))
    
    eval (Or e1 e2) m | asBool (eval e1 m) = VBool True
                      | otherwise = VBool (asBool (eval e2 m))
    
    eval (Not e) m = VBool $ not $ asBool $ eval e m


    
    ----------
    -- exec --
    ----------
    exec :: WStmt -> Memory -> IO Memory
    exec Empty m = return m
               
    exec (VarDecl s e) m | not (definedInThisScope m) = return $ (s, eval e m) : m
                         | otherwise = error $ "Variable " ++ s ++ " already defined in this scope"
        where
          definedInThisScope (hd@(d, _):ds) | isMarker hd = False
                                            | d == s = True
                                            | otherwise = definedInThisScope ds                                              
                                                          
    exec (Assign s e) m = return $ replaceFirstDef (eval e m) m
        where replaceFirstDef _ [] = error $ "Undefined variable " ++ s ++ " in assignment"
              replaceFirstDef v (hd@(n, _):m) | n == s = (n, v):m
                                              | otherwise = hd:replaceFirstDef v m 
                                                        
    exec (If e s1 s2) m | eval e m == VBool True = exec s1 m
                        | eval e m == VBool False = exec s2 m
                        | otherwise = error "Non-boolean in condition of if"
                                  
    exec (While e s) m | eval e m == VBool True = exec s m >>= \m' ->
                                                  exec (While e s) m'  
                       | eval e m == VBool False = return m
                       | otherwise = error "Non-boolean in condition of while"
    
    exec (Block ss) m = bexec ss (marker:m) >>= \m' -> return (popMarker m')
        where bexec [] m = return m
              bexec (s:ss) m = exec s m >>= \m' ->
                               bexec ss m'
              popMarker [] = []
              popMarker (x:xs) | isMarker x = xs
                               | otherwise = popMarker xs
    
    exec (Print e) m = putStr (show (eval e m)) >> return m

    exec (DebugMEM) m = putStr (show m) >> return m

    exec (Function name param blk) m =  case lookup name m of
                                            Nothing -> return ((name, FunctionHeader param blk):m)
                                            Just (FunctionHeader _ _) -> error $ "Invalid name, a function with name "++  name ++  " has been already defined"
                                            Just _ -> error $ "A varible with name "++ name  ++" already exists"
        --calc parameters >> return m

    exec (Call name args) m = case lookup name m of 
                                    Nothing -> error $ "function "++ name ++" has not been defined"
                                    Just (FunctionHeader param (Block blk)) | length param == length args -> exec (Block ((initArgs param args m)++ blk) ) m
                                    Just (FunctionHeader param (Block blk)) -> error $ "Expected number of arguments and paramter to match in "++ name ++". However received " 
                                                                            ++ show (length args) ++ " arguments to fit " ++ show (length param) ++ " parameters"
                                    Just (_) -> error $ name ++ "is a varible and not a function, perhaps try removing ()"

    calc :: [WValue] -> IO()
    calc [] = putStr "<- end" >> return ()
    calc (a :xs) = putStr (show a) >> putStr ("--") >> calc (xs) >> return ()

    initArgs :: [WValue] -> [WExp] -> Memory -> [WStmt]
    initArgs [] [] mem = []
    initArgs (VString p:aram) (a:rgs) mem = (VarDecl p (Val(eval a mem))):(initArgs aram rgs mem)
