
(deftemplate usuari
   (slot edat (type INTEGER))
   (slot ingressos (type NUMBER))        ; ingresos netos mensuales del hogar (€)
   (slot despeses (type NUMBER))         ; gastos mensuales sin cuotas de deudas (€)
   (slot estalvis (type NUMBER))         ; ahorros acumulados (€)
   (slot quota-deutes (type NUMBER))     ; cuotas mensuales de préstamos/tarjetas, SIN hipoteca (€)
   (slot quota-hipoteca (type NUMBER))   ; cuota mensual de la hipoteca (€), 0 si no tiene
   (slot situacio (allowed-values sol parella fills))
   (slot nomes-minim-targeta (allowed-values si no)))

(deftemplate indicadors
   (slot capacitat-estalvi) (slot taxa-estalvi)
   (slot ratio-deute) (slot ratio-total) (slot mesos-colxo) (slot mesos-objectiu))

(deftemplate diagnostic (slot tipus))

(deftemplate consell
   (slot guia) (slot regla) (slot text))

;;; ---------- FASE 1: cálculo de indicadores ----------
(defrule calcular-indicadors
   (usuari (ingressos ?i&:(> ?i 0)) (despeses ?d) (estalvis ?e)
           (quota-deutes ?q) (quota-hipoteca ?h) (situacio ?s))
   =>
   (bind ?cap (- ?i ?d ?q ?h))
   (bind ?obj (if (eq ?s fills) then 6 else 3))
   (assert (indicadors
      (capacitat-estalvi ?cap)
      (taxa-estalvi (* 100.0 (/ ?cap ?i)))
      (ratio-deute (* 100.0 (/ ?q ?i)))
      (ratio-total (* 100.0 (/ (+ ?q ?h) ?i)))
      (mesos-colxo (if (> (+ ?d ?q ?h) 0) then (/ ?e (+ ?d ?q ?h)) else 99))
      (mesos-objectiu ?obj))))

;;; ---------- FASE 2: diagnósticos ----------
;; Guía PRESUPUESTO
(defrule diag-deficit
   (indicadors (capacitat-estalvi ?c&:(< ?c 0)))
   => (assert (diagnostic (tipus deficit))))

(defrule diag-estalvi-insuficient
   (indicadors (capacitat-estalvi ?c&:(>= ?c 0)) (taxa-estalvi ?t&:(< ?t 10)))
   => (assert (diagnostic (tipus estalvi-baix))))

(defrule diag-estalvi-correcte
   (indicadors (taxa-estalvi ?t&:(>= ?t 10)))
   => (assert (diagnostic (tipus estalvi-ok))))

(defrule diag-sense-colxo
   (indicadors (mesos-colxo ?m) (mesos-objectiu ?o&:(< ?m ?o)))
   => (assert (diagnostic (tipus colxo-insuficient))))

;; Guía ENDEUDAMIENTO (tabla orientativa según la edad, sin hipoteca)
(defrule diag-deute-alerta-menor-55
   (usuari (edat ?e&:(< ?e 55)))
   (indicadors (ratio-deute ?r&:(> ?r 15)&:(<= ?r 20)))
   => (assert (diagnostic (tipus deute-compte))))

(defrule diag-deute-problema-menor-55
   (usuari (edat ?e&:(< ?e 55)))
   (indicadors (ratio-deute ?r&:(> ?r 20)))
   => (assert (diagnostic (tipus deute-problema))))

(defrule diag-deute-alerta-major-55
   (usuari (edat ?e&:(>= ?e 55)))
   (indicadors (ratio-deute ?r&:(> ?r 10)&:(<= ?r 15)))
   => (assert (diagnostic (tipus deute-compte))))

(defrule diag-deute-problema-major-55
   (usuari (edat ?e&:(>= ?e 55)))
   (indicadors (ratio-deute ?r&:(> ?r 15)))
   => (assert (diagnostic (tipus deute-problema))))

(defrule diag-deute-total-hipoteca
   (indicadors (ratio-total ?r&:(> ?r 40)))
   => (assert (diagnostic (tipus deute-total-alt))))

;; Guía JUBILACIÓN (etapa vital)
(defrule diag-etapa-jove
   (usuari (edat ?e&:(< ?e 40)))
   => (assert (diagnostic (tipus jubilacio-lluny))))

(defrule diag-etapa-mitjana
   (usuari (edat ?e&:(>= ?e 40)&:(< ?e 55)))
   => (assert (diagnostic (tipus jubilacio-planificar))))

(defrule diag-etapa-propera
   (usuari (edat ?e&:(>= ?e 55)&:(< ?e 67)))
   => (assert (diagnostic (tipus jubilacio-propera))))

(defrule diag-jubilat
   (usuari (edat ?e&:(>= ?e 67)))
   => (assert (diagnostic (tipus jubilat))))

;;; ---------- FASE 3: consejos ----------
;; --- Presupuesto ---
(defrule consell-deficit
   (diagnostic (tipus deficit))
   =>
   (assert (consell (guia Pressupost) (regla consell-deficit)
      (text "Gastas más de lo que ingresas. Haz un presupuesto clasificando los gastos en fijos, variables necesarios y discrecionales (cenas fuera, suscripciones...) y recorta primero los discrecionales; si no es suficiente, busca cómo aumentar los ingresos."))))

(defrule consell-estalvi-baix
   (diagnostic (tipus estalvi-baix))
   (usuari (ingressos ?i))
   =>
   (assert (consell (guia Pressupost) (regla consell-estalvi-baix)
      (text (str-cat "Ahorras menos del 10% de tus ingresos. Intenta reservar cada mes unos " (integer (* 0.10 ?i)) " euros (el 10%) y trátalos como un gasto fijo obligatorio más.")))))

(defrule consell-estalvi-ok
   (diagnostic (tipus estalvi-ok))
   =>
   (assert (consell (guia Pressupost) (regla consell-estalvi-ok)
      (text "Muy bien: tu capacidad de ahorro supera el 10% de tus ingresos. Asigna este ahorro a objetivos concretos (colchón, jubilación, vivienda...)."))))

(defrule consell-colxo
   (diagnostic (tipus colxo-insuficient))
   (indicadors (mesos-objectiu ?o))
   (usuari (situacio ?s))
   =>
   (assert (consell (guia Pressupost) (regla consell-colxo)
      (text (str-cat "Tu fondo de emergencia es insuficiente. Construye un colchón para imprevistos (una avería, el dentista, perder el trabajo) de unos " ?o " meses de gastos"
                     (if (eq ?s fills) then " (más alto porque tienes hijos a cargo)." else "."))))))

;; --- Endeudamiento ---
(defrule consell-deute-compte
   (diagnostic (tipus deute-compte))
   =>
   (assert (consell (guia Endeutament) (regla consell-deute-compte)
      (text "Cuidado: las cuotas de tus deudas (sin hipoteca) se acercan al límite recomendado para tu edad. Evita contratar nuevos préstamos y, antes de hacerlo, pregúntate si lo necesitas ahora o puedes ahorrar para pagar al contado."))))

(defrule consell-deute-problema
   (diagnostic (tipus deute-problema))
   =>
   (assert (consell (guia Endeutament) (regla consell-deute-problema)
      (text "Las cuotas de tus deudas superan el límite recomendado (15-20% de los ingresos netos). Haz una lista de todo lo que debes, liquida primero las deudas con intereses más altos (tarjetas, créditos rápidos) y no pidas un préstamo para pagar otro."))))

(defrule consell-deute-total
   (diagnostic (tipus deute-total-alt))
   =>
   (assert (consell (guia Endeutament) (regla consell-deute-total)
      (text "Sumando la hipoteca, tus deudas superan el 40% de los ingresos. Es un nivel de riesgo: no asumas nuevas deudas y revisa el presupuesto para reducirlas."))))

(defrule consell-minim-targeta
   (usuari (nomes-minim-targeta si))
   =>
   (assert (consell (guia Endeutament) (regla consell-minim-targeta)
      (text "Pagar solo el mínimo de la tarjeta es una señal de alerta: alarga la deuda y multiplica los intereses. Paga más del mínimo y usa efectivo para los gastos del día a día."))))

(defrule consell-sense-colxo-amb-deute
   (diagnostic (tipus colxo-insuficient))
   (indicadors (ratio-deute ?r&:(> ?r 0)))
   =>
   (assert (consell (guia Endeutament) (regla consell-sense-colxo-amb-deute)
      (text "Tener deudas sin fondo de emergencia es una de las señales de riesgo de sobreendeudamiento: cualquier imprevisto te obligaría a endeudarte más."))))

;; --- Jubilación ---
(defrule consell-jubilacio-jove
   (diagnostic (tipus jubilacio-lluny))
   (diagnostic (tipus estalvi-ok))
   =>
   (assert (consell (guia Jubilacio) (regla consell-jubilacio-jove)
      (text "Nunca es demasiado pronto para pensar en la jubilación: destinar ya una pequeña parte del ahorro al largo plazo te permitirá aprovechar el efecto del tiempo."))))

(defrule consell-jubilacio-jove-prioritats
   (diagnostic (tipus jubilacio-lluny))
   (diagnostic (tipus estalvi-baix|deficit))
   =>
   (assert (consell (guia Jubilacio) (regla consell-jubilacio-jove-prioritats)
      (text "Eres joven y tienes tiempo para la jubilación, pero ahora mismo la prioridad es ordenar el presupuesto, crear el colchón y reducir las deudas. Cuando lo tengas, empieza a ahorrar a largo plazo."))))

(defrule consell-jubilacio-planificar
   (diagnostic (tipus jubilacio-planificar))
   (usuari (ingressos ?i))
   =>
   (assert (consell (guia Jubilacio) (regla consell-jubilacio-planificar)
      (text (str-cat "En la jubilación necesitarás entre el 70% y el 90% de tus ingresos actuales (" (integer (* 0.7 ?i)) "-" (integer (* 0.9 ?i)) " euros/mes). Consulta la pensión pública prevista (seg-social.es) y cubre la diferencia con un plan de pensiones o un PPA, que desgravan en el IRPF.")))))

(defrule consell-jubilacio-propera
   (diagnostic (tipus jubilacio-propera))
   =>
   (assert (consell (guia Jubilacio) (regla consell-jubilacio-propera)
      (text "La jubilación está cerca: aumenta el ahorro tanto como puedas, valora un PIAS o una renta vitalicia y, si es posible, retrasa la jubilación para mejorar la pensión."))))

(defrule consell-jubilacio-hipoteca
   (usuari (edat ?e&:(>= ?e 55)) (quota-hipoteca ?h&:(> ?h 0)))
   =>
   (assert (consell (guia Jubilacio) (regla consell-jubilacio-hipoteca)
      (text "Intenta terminar de pagar (o reducir) la hipoteca antes de jubilarte, porque tus ingresos bajarán."))))

(defrule consell-jubilat
   (diagnostic (tipus jubilat))
   =>
   (assert (consell (guia Jubilacio) (regla consell-jubilat)
      (text "Ya estás en edad de jubilación: ajusta el presupuesto a tus nuevos ingresos y ten en cuenta que los gastos de salud y las primas de los seguros aumentan con la edad."))))
