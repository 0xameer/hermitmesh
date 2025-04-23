;; I'm naming every function I can with the my-org-ledger prefix,
;; because these are temporary, pre-alpha attempts, intended to
;; elict comments from real programmers
;;
;; This code is copyright Ben Alexander
;; You have license to use, copy, and create derivative works
;; under the terms of the General Public License (version 2 or later).
;;
(defvar my-org-ledger-file-name "my-org-ledger-sample.ledger"

"This variable is the name of a file that will be overwritten during the processing of an org-mode file. OVERWRITTEN WITHOUT WARNING!") ;; except for this warning here



(defun my-org-ledger-create-entry ()
   "this function retreives the LEDGER_DATE, LEDGER_REFERENCE (if it
   exists), and the LEDGER_DESCRIPTION properites of the current
   headline and formats them as the beginning of a new ledger entry"

   (concat
      "\n" ;; a blank line separates ledger entries
      (format-time-string "%Y/%m/%d"

(org-time-string-to-time (org-entry-get (point) "LEDGER_DATE") ) t) ;; Wouldn't it be nice if the timestamps repeat intervals were converted ;; to appropriate ledger syntax here? Does org-mode have some timestamp

      ;; property retrievals I could use?
      ;;
      ;; Also, I need to add support for "effective dates"

      (if (> (length (org-entry-get (point) "LEDGER_REFERENCE")) 0)
         (concat " (" (org-entry-get (point) "LEDGER_REFERENCE") ") ")
         " ")

(or (org-entry-get (point) "LEDGER_DESCRIPTION") (org-get- heading))

      "\n" ;; I assume the cursor starts on a newline -- make it so!
   )
)

(defun my-org-ledger-create-transaction ()

"this function retreives the LEDGER_ACCOUNT (or headline), LEDGER_AMOUNT

   and formats them as a continuation of the existing ledger entry"

   (concat
      " "  ;; ledger transactions must begin with whitespace
      (or (org-entry-get (point) "LEDGER_ACCOUNT")
          (org-get-heading))
      "  "  ;; two spaces separate account name from amount
      (org-entry-get (point) "LEDGER_AMOUNT")
      "\n" ;; I assume the cursor starts on a newline -- make it so!
   )
)


(defun my-org-ledger-map-entries-helper ()

"this function passed to org-map-entries to format headlines to ledger style

   plain text.  It chooses my-org-ledger-create-entry or

my-org-ledger-create-transation based on the LEDGER property. Those functions

   return the actual data that org-map-entries collects"

(cond ((string= (org-entry-get (point) "LEDGER") "entry") (my-org- ledger-create-entry)) ((string= (org-entry-get (point) "LEDGER") "transaction") (my- org-ledger-create-transaction))

))


(defun my-org-ledger ()

"this function generates a properly formatted ledger file from the org-mode headlines based on properties stored in the org-mode property drawer. The file refered to by my-org-ledger-file-name is OVERWRITTEN WITHOUT WARNING. (you have been warned, again)


The properties used are of the form LEDGER_.*

:LEDGER: entry|transaction => entries (headings) contain transactions (sub-headings)

For ledger entries, the following properties are used

:LEDGER: entry => Means this is the beginning of a new ledger entry. Entries (in the parlance of ledger) may contain

                         multiple transactions

:LEDGER_DATE: <2009-01-01 Thu> => An org-mode timestamp.

:LEDGER_REFERENCE: chq 101 => There's a place for this in the ledger syntax.

                              Any string is legal.

:LEDGER_DESCRIPTION: => if this is missing, the org-mode headline is used


For ledger transactions, the follwoing properties are used

:LEDGER: transaction  => Means this headline is a transaction.
                         It should be a sub-heading of some 'entry'

:LEDGER_ACCOUNT:      => a colon:delimited:account:as:used:by:ledger
:LEDGER_AMOUNT: £10  => Any legal amount for ledger.

Any currency symbol or code is considered legal, e.g.

:LEDGER_AMOUNT: 10 GBP
:LEDGER_AMOUNT: $10
:LEDGER_AMOUNT: 10 STICKS_OR_STONES
"

  (interactive)

(let ((ledger-text (org-map-entries 'my-org-ledger-map-entries- helper "+LEDGER={transaction\\\|entry}"))) (with-temp-file my-org-ledger-file-name (dolist (str ledger-text) (insert str)))

  ))
(provide 'my-ledger)
