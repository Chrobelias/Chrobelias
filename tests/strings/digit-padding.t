A digit-string part whose value is known as an integer must keep its leading
zeros inside a concatenation: |t| = 3 and str.to_int(t) = 0 make t = "000",
so s = t·"1"·u is "00010000", not "010000".

  $ cat > part.smt2 <<-EOF
  > (set-logic QF_SLIA)
  > (declare-fun s () String)
  > (declare-fun t () String)
  > (declare-fun u () String)
  > (assert (str.in_re s (re.+ (re.range "0" "9"))))
  > (assert (= s (str.++ t "1" u)))
  > (assert (= (str.len t) 3))
  > (assert (= (str.len u) 4))
  > (assert (= (str.to_int t) 0))
  > (check-sat)
  > (get-model)
  > EOF
  $ Chro --check-model part.smt2
  sat (nfa)
  (
     (define-fun s () String
      "00010000")
     (define-fun t () String
      "000")
     (define-fun u () String
      "0000")
  )

The same for a part introduced by splitting at str.at and left free: its
default value 0 stands for eleven zeros, so |s| = 12.

  $ cat > at.smt2 <<-EOF
  > (set-logic QF_SLIA)
  > (declare-fun s () String)
  > (assert (str.in_re s (re.+ (re.range "0" "9"))))
  > (assert (= (str.len s) 12))
  > (assert (= (str.at s 0) "1"))
  > (check-sat)
  > (get-model)
  > EOF
  $ Chro --check-model at.smt2
  sat (nfa)
  (
     (define-fun s () String
      "100000000000")
  )
