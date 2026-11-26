module Sut where

import Modelo

sutCorreto :: Estado -> Evento -> (Estado, Saida)
sutCorreto estado evento
  | estado == Aberta   && evento == Fechar     = (Fechada,  Ok)
  | estado == Fechada  && evento == Abrir      = (Aberta,   Ok)
  | estado == Fechada  && evento == Trancar    = (Trancada, Ok)
  | estado == Trancada && evento == Destrancar = (Fechada,  Ok)
  | otherwise                                  = (estado,   Recusado)


sutBugado :: Estado -> Evento -> (Estado, Saida)
sutBugado estado evento
  | estado == Aberta   && evento == Fechar     = (Fechada,  Ok)
  | estado == Fechada  && evento == Abrir      = (Aberta,   Ok)
  | estado /= Trancada && evento == Trancar    = (Trancada, Ok) 
  | estado == Trancada && evento == Destrancar = (Fechada,  Ok)
  | otherwise                                  = (estado,   Recusado)
