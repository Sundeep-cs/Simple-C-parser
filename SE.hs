module SE where 

import Control.Applicative (Applicative(..))
import Control.Monad (liftM, ap)

newtype SEMonad s e a = SEMonad (s -> (Either e a, s))

instance Functor (SEMonad s e) where
    fmap = liftM
 
instance Applicative (SEMonad s e) where
    pure a = SEMonad $ \s -> (Right a, s)
    (<*>) = ap
  
instance Monad (SEMonad s e) where
    (SEMonad p) >>= f =
        SEMonad $ \s ->
            case p s of
              (Right v, s') ->
                  let (SEMonad q) = f v
                  in q s'
              (Left e, s') -> (Left e, s')
    return = pure 

runState (SEMonad f) st = f st                                 
evalState m = fst . runState m
get = SEMonad $ \s -> (Right s, s)
put s = SEMonad $ \_ -> (Right (), s)
modify f = SEMonad $ \s -> (Right (), f s)
throwError e = SEMonad $ \s -> (Left e, s)
