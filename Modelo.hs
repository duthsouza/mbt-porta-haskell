module Modelo where

data Estado = Aberta | Fechada | Trancada
  deriving (Show, Eq)

data Evento = Abrir | Fechar | Trancar | Destrancar
  deriving (Show, Eq)

data Saida = Ok | Recusado
  deriving (Show, Eq)

estadoInicial :: Estado
estadoInicial = Fechada

todosEstados :: [Estado]
todosEstados = [Aberta, Fechada, Trancada]

todosEventos :: [Evento]
todosEventos = [Abrir, Fechar, Trancar, Destrancar]
