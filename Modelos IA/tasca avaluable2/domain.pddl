
(define (domain drons-mallorca)
    (:requirements :strips :typing)
    (:types drone hospital paquet)

    (:predicates
        (dron-a ?d - drone ?h - hospital)        ; el dron ?d está en el hospital ?h
        (paquet-a ?p - paquet ?h - hospital)     ; el paquete ?p está en el hospital ?h
        (carregant ?d - drone ?p - paquet)       ; el dron ?d transporta el paquete ?p
        (dron-buit ?d - drone))                  ; el dron ?d no lleva ningún paquete

    ;; Volar de un hospital a otro
    (:action fly
        :parameters (?d - drone ?from - hospital ?to - hospital)
        :precondition (dron-a ?d ?from)
        :effect (and (not (dron-a ?d ?from)) (dron-a ?d ?to)))

    ;; Cargar un paquete que está en el mismo hospital que el dron
    (:action load
        :parameters (?d - drone ?p - paquet ?h - hospital)
        :precondition (and (dron-a ?d ?h) (paquet-a ?p ?h) (dron-buit ?d))
        :effect (and (not (paquet-a ?p ?h)) (not (dron-buit ?d)) (carregant ?d ?p)))

    ;; Descargar el paquete en el hospital donde está el dron
    (:action unload
        :parameters (?d - drone ?p - paquet ?h - hospital)
        :precondition (and (dron-a ?d ?h) (carregant ?d ?p))
        :effect (and (not (carregant ?d ?p)) (dron-buit ?d) (paquet-a ?p ?h)))
)
