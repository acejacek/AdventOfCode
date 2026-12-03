#lang racket

(define ls (list
            ; 0        9ab
            "123 328  51 64 "
            " 45 64  387 23 "
            "  6 98  215 314"
            " *   +   *   + "))

; input -> list of bytes
; result (432 12 34 56 2) array of decoded numbers, and in last column index of next group
(define  (proc-group merged len i)
  (let* ([nr-rows (length ls)])
        ; [len (bytes-length (car ls))])
    
  (let ([column-sum (for/fold ([result 0])
                              ([ver (in-range i (bytes-length merged) len)]) ; walk all verses in input
                      
                      (let* ([nbr (- (bytes-ref merged ver) 48)]
                             [nbr (if (negative? nbr) 0 nbr)])
                        (displayln (list ver " of " (bytes-length merged)))
                        
                        (cond
                          [(zero? nbr) result]
                          [else (+ (* 10 result) nbr)])))])
    (cond
      ; of sum is 0, then all digits in cilumn sum to zero, means end of group
      [(zero? column-sum) (cons (add1 i) empty)] ; done. attach index of column next calc should start from
      [(>= i len) (cons i empty)] ; very last element od byte string
      [else
       (cons column-sum (proc-group merged len (add1 i)))]))))


(define (process-all inp)
  (let* ([ls (for/list ([line inp])          ; read input as strings
               (string->bytes/locale line))] ; convert to byte-strings
         [long-bytes (bytes-append* ls)] ; merge into one long pass
         [len (bytes-length (car ls))]) ; but keep length of individual line, will be needed as offset
    (let scan ([i 0])
      (let* ([result (proc-group long-bytes len i)]
             [group-number (drop-right result 1)]
             [new-idx (last result)])
        ;(displayln (list "res" result))
        ;(displayln (list "gr nr" group-number))
        ;(displayln (list "new idx" new-idx))
        (cond
          [(> len new-idx) (cons group-number (scan new-idx))]
          [else (cons group-number empty)])))))

(process-all ls)
