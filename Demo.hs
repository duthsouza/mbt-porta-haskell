module Demo where

import Modelo
import Sut
import Executor
import Gerador

linhaDoTeste :: (Estado -> Evento -> (Estado, Saida)) -> (Int, [Evento]) -> String
linhaDoTeste sut (numero, eventos) =
  "  Teste " ++ show numero ++ " " ++ show eventos ++ " -> " ++ mostrarVeredito (executar sut eventos)

juntarLinhas :: [String] -> String
juntarLinhas linhas = foldl (\texto linha -> texto ++ linha ++ "\n") "" linhas

relatorio :: String -> (Estado -> Evento -> (Estado, Saida)) -> [[Evento]] -> String
relatorio titulo sut testes = juntarLinhas ([cabecalho] ++ linhasTestes ++ [resumo, cobertura, ""])
  where
    cabecalho    = "=== " ++ titulo ++ " ==="
    linhasTestes = map (linhaDoTeste sut) (zip [1 ..] testes)   -- zip numera os testes: (1,t1), (2,t2)...
    vereditos    = map (executar sut) testes
    passaram     = length (filter (== Passou) vereditos)
    falharam     = length testes - passaram
    resumo       = "  Resumo: " ++ show passaram ++ " passaram, " ++ show falharam
                   ++ " falharam (de " ++ show (length testes) ++ " testes)"
    cobertura    = "  Estados cobertos: " ++ show (length (estadosCobertos testes))
                   ++ "/" ++ show (length todosEstados)
                   ++ " | Pares (estado,evento) cobertos: " ++ show (length (paresCobertos testes))
                   ++ "/" ++ show (length todosEstados * length todosEventos)

demo :: IO ()
demo = putStrLn (  relatorio "Criterio 1 (cobertura de ESTADOS) x SUT CORRETO"     sutCorreto testesEstados
                ++ relatorio "Criterio 1 (cobertura de ESTADOS) x SUT BUGADO"      sutBugado  testesEstados
                ++ relatorio "Criterio 2 (cobertura de TRANSICOES) x SUT CORRETO"  sutCorreto testesTransicoes
                ++ relatorio "Criterio 2 (cobertura de TRANSICOES) x SUT BUGADO"   sutBugado  testesTransicoes
                ++ "CONCLUSAO: a cobertura de estados NAO achou o bug;\n"
                ++ "a cobertura de transicoes achou o bug automaticamente (Trancar com a porta Aberta)." )
