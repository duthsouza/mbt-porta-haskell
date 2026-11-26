module Gerador where

import Modelo

destino :: [Evento] -> Estado
destino eventos = foldl proximoEstado estadoInicial eventos

sequencias :: Int -> [[Evento]]
sequencias 0 = [[]]
sequencias k = [ s ++ [ev] | s <- sequencias (k - 1), ev <- todosEventos ]

caminhosAte :: Estado -> [[Evento]]
caminhosAte alvo =
  [ s | k <- [0 .. length todosEstados - 1], s <- sequencias k, destino s == alvo ]

menorCaminho :: Estado -> [[Evento]]
menorCaminho alvo = take 1 (caminhosAte alvo)

testesEstados :: [[Evento]]
testesEstados = [ cam | e <- todosEstados, cam <- menorCaminho e, cam /= [] ]

testesTransicoes :: [[Evento]]
testesTransicoes = [ cam ++ [ev] | e <- todosEstados, cam <- menorCaminho e, ev <- todosEventos ]

estadosDoTeste :: [Evento] -> [Estado]
estadosDoTeste eventos = [ destino (take k eventos) | k <- [0 .. length eventos] ]

passosDoTeste :: [Evento] -> [(Estado, Evento)]
passosDoTeste eventos = percorrer estadoInicial eventos
  where
    percorrer _      []           = []
    percorrer estado (ev : resto) = (estado, ev) : percorrer (proximoEstado estado ev) resto

estadosCobertos :: [[Evento]] -> [Estado]
estadosCobertos testes = filter (\e -> elem e visitados) todosEstados
  where
    visitados = concat (map estadosDoTeste testes)

paresCobertos :: [[Evento]] -> [(Estado, Evento)]
paresCobertos testes =
  [ (e, ev) | e <- todosEstados, ev <- todosEventos, elem (e, ev) exercitados ]
  where
    exercitados = concat (map passosDoTeste testes)
