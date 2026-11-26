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

modelo :: Estado -> Evento -> (Estado, Saida)
modelo Aberta   Fechar     = (Fechada,  Ok)
modelo Fechada  Abrir      = (Aberta,   Ok)
modelo Fechada  Trancar    = (Trancada, Ok)
modelo Trancada Destrancar = (Fechada,  Ok)
modelo estado   _          = (estado,   Recusado)

proximoEstado :: Estado -> Evento -> Estado
proximoEstado estado evento = fst (modelo estado evento)