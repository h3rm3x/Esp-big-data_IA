
(define (problem entrega-vacunes)
    (:domain drons-mallorca)
    (:objects
        dron1 - drone
        HSE HI HM - hospital
        vacunes - paquet)
    (:init
        (dron-a dron1 HSE)       ; el dron está en Son Espases
        (dron-buit dron1)
        (paquet-a vacunes HI))   ; las vacunas están en el Hospital de Inca
    (:goal
        (paquet-a vacunes HM))   ; queremos las vacunas en el Hospital de Manacor
)
