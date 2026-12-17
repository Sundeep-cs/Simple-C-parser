module WTypeChecker where

import Control.Monad (when, mapM_)
import SE
import W

data WType = TyInt | TyBool | TyString deriving (Eq, Show)

typeOf :: WExp -> SEMonad [(String, WType)] [Char] WType                        
typeOf (Val (VInt _)) = return TyInt
typeOf (Val (VBool _)) = return TyBool
typeOf (Val (VString _)) = return TyString
                         
typeOf (Var s) = do
  env <- get 
  case lookup s env of
    Just ty -> return ty
    Nothing -> throwError $ "Undefined variable " ++ s

typeOf (Plus e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in + operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in + operation"
    return TyInt
typeOf (Minus e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in - operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in - operation"
    return TyInt
typeOf (Multiplies e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in * operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in * operation"  
    return TyInt
typeOf (Divides e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in / operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in / operation"
    return TyInt

typeOf (Equals eq1 eq2) = do
    ty1 <- typeOf eq1
    ty2 <- typeOf eq2
    when (ty1 /= ty2) $ throwError $ "Expected type " ++ show ty1 ++ ", however got type " ++ show ty2 ++ " in == operation"
    when (ty1 == TyString) $ throwError $ "Expected type Int or Bool, however go type String"
    return TyBool
typeOf (NotEqual eq1 eq2) = do
    ty1 <- typeOf eq1
    ty2 <- typeOf eq2
    when (ty1 /= ty2) $ throwError $ "Expected type " ++ show ty1 ++ ", however got type " ++ show ty2  ++ " in /= operation"
    when (ty1 == TyString) $ throwError $ "Expected type Int or Bool, however go type String"
    return TyBool

typeOf (Greater e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in > operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in > operation"
    return TyBool
typeOf (GreaterOrEqual e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in >= operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in >= operation"
    return TyBool
typeOf (Less e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in < operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in < operation"
    return TyBool
typeOf (LessOrEqual e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyInt) $ throwError $ show e1 ++ " should have type int in <= operation"
    when (ty2 /= TyInt) $ throwError $ show e2 ++ " should have type int in <= operation"
    return TyBool


typeOf (And e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyBool) $ throwError $ show e1 ++ " should have type bool in && operation"
    when (ty2 /= TyBool) $ throwError $ show e2 ++ " should have type bool in && operation"
    return TyBool
typeOf (Or e1 e2) = do
    ty1 <- typeOf e1
    ty2 <- typeOf e2
    when (ty1 /= TyBool) $ throwError $ show e1 ++ " should have type bool in || operation"
    when (ty2 /= TyBool) $ throwError $ show e2 ++ " should have type bool in || operation"
    return TyBool
typeOf (Not e1) = do
    ty1 <- typeOf e1
    when (ty1 /= TyBool) $ throwError $ show e1 ++ " should have type bool in ! operation"
    return TyBool

typeOk :: WStmt -> SEMonad [(String, WType)] [Char] ()

typeOk (Empty) = return ()
typeOk (VarDecl v e) = do
    env <- get
    if definedInThisScope v env
    then throwError $ "Variable " ++ v ++ " already defined in this scope"
    else do tye <- typeOf e
            modify ((v, tye):)

typeOk (Assign s e) = do
    env <- get 
    case lookup s env of 
        Nothing -> throwError $ "Variable " ++ s ++ " not defined"
        Just tys -> do 
            tye <- typeOf e
            when (tye /= tys) $ throwError $ "Variable " ++ s ++ " has type " ++ show tys ++
                            " but is assigned an expression of type " ++ show tye
                            
typeOk (Print e) = typeOf e >> return ()

typeOk (If stmt blk1 blk2) = do
    condTy <-typeOf stmt
    when (condTy /= TyBool) $ throwError $ "Expected type bool instead recived type " ++ show condTy ++ " in if condition"
    typeOk blk1
    typeOk blk2
typeOk (While stmt blk1) = do
    condTy <-typeOf stmt
    when (condTy /= TyBool) $ throwError $ "Expected type bool instead recived type " ++ show condTy ++ " in while condition"
    typeOk blk1
    
typeOk (Block blk) = do
    mem<-get
    put (tyMarker:mem)
    typeLis blk
    memRe<-get
    put (popTyMarker memRe)

typeOk (Function name prm blk) = return ()
typeOk (DebugMEM) = return()
typeOk (Call name args) = return ()

typeLis [] = typeOk Empty
typeLis [a] = do typeOk a
typeLis (h:til) =do
    typeOk h
    typeLis til
    
-- Some helper definitions
tyMarker = ("|", TyBool)
isTyMarker (x, _) = x == "|"

popTyMarker [] = []
popTyMarker (x:xs) | isTyMarker x = xs
                   | otherwise = popTyMarker xs
                   
definedInThisScope v (hd@(d, _):ds) | isTyMarker hd = False
                                    | d == v = True
                                    | otherwise = definedInThisScope v ds
definedInThisScope _ [] = False
