module Executor where

import Modelo

data Veredito = Passou
              | Falhou Int Evento (Estado, Saida) (Estado, Saida)
  deriving (Show, Eq)

executar :: (Estado -> Evento -> (Estado, Saida)) -> [Evento] -> Veredito
executar sut eventos = comparar sut 1 estadoInicial eventos

comparar :: (Estado -> Evento -> (Estado, Saida)) -> Int -> Estado -> [Evento] -> Veredito
comparar _   _ _      []             = Passou   
comparar sut n estado (evento:resto)
  | esperado == obtido = comparar sut (n + 1) (fst esperado) resto   
  | otherwise          = Falhou n evento esperado obtido            
  where
    esperado = modelo estado evento   
    obtido   = sut estado evento      


mostrarVeredito :: Veredito -> String
mostrarVeredito Passou = "PASSOU"
mostrarVeredito (Falhou n evento esperado obtido) =
  "FALHOU no passo " ++ show n ++ " (evento " ++ show evento ++ "): modelo esperava "
  ++ show esperado ++ ", SUT devolveu " ++ show obtido
