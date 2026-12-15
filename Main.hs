module Main where
  
    import System.Environment (getArgs)
    import Control.Monad (when)
      
    import W
    import WParser

    import SE
    import WTypeChecker

    main = do
      args <- getArgs -- get the command line arguments
    
      let (a:as) = args
      let debug = a == "-d"
      let fileName = if debug then as !! 0 else a
    
      str <- readFile fileName
    
      let prog = parse wprogram str 
    
      when debug $ print "AST:" >> print prog
      let ast = case prog of 
                  [(p, [])] -> p
                  [(_, inp)] -> error ("Unused program text: " 
                                       ++ take 256 inp) -- this helps in debugging
                  [] -> error "Syntax error"
                  _ -> error "Ambiguous parses"

      case evalState (typeOk ast) [] of
        (Left s) -> error s
        (Right _) -> return ()                       

      result <- exec ast []
    
      when debug $ print "AST:" >> print prog
      when debug $ print "RESULT:" >> print result
