Digit parts keep leading zeros:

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

A free part after str.at:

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

A part of length 0 is empty:

  $ cat > empty-part.smt2 <<-EOF
  > (set-logic QF_SLIA)
  > (declare-fun s () String)
  > (declare-fun y () Int)
  > (assert (= (str.len s) 9))
  > (assert (= (str.at s 2) "1"))
  > (assert (= (str.to_int (str.substr s 3 6)) y))
  > (assert (= y 5))
  > (check-sat)
  > (get-model)
  > EOF
  $ Chro --check-model empty-part.smt2
  sat (under int)
  (
     (define-fun s () String
      " 01000005")
     (define-fun y () Int
      5)
  )

A value known only after substitution:

  $ cat > late-value.smt2 <<-EOF
  > (set-logic QF_SLIA)
  > (declare-fun s () String)
  > (declare-fun y () Int)
  > (assert (= (str.len s) 6))
  > (assert (= (str.at s 2) "0"))
  > (assert (= (str.to_int s) y))
  > (assert (= y 7))
  > (check-sat)
  > (get-model)
  > EOF
  $ Chro --check-model late-value.smt2
  sat (under int)
  (
     (define-fun s () String
      "000007")
     (define-fun y () Int
      7)
  )

"Any character" labels give '0', not a NUL byte:

  $ cat > any-char.smt2 <<-EOF
  > (set-logic QF_SLIA)
  > (declare-fun s () String)
  > (assert (str.contains s "ab"))
  > (assert (>= (str.len s) 5))
  > (assert (= (str.at s 0) "z"))
  > (check-sat)
  > (get-model)
  > EOF
  $ Chro --check-model any-char.smt2
  sat (under int)
  (
     (define-fun s () String
      "zab00")
  )
