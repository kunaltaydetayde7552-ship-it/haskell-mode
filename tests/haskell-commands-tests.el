;;; haskell-commands-tests.el  -*- lexical-binding: t -*-

;;; Code:

(require 'ert)
(require 'cl-lib)
(require 'haskell-commands)

(defmacro haskell-commands-test-with-reply (reply &rest body)
  "Evaluate BODY with the synchronous GHCi reply stubbed to REPLY."
  (declare (indent 1) (debug t))
  `(cl-letf (((symbol-function 'haskell-interactive-process)
              (lambda () 'test-process))
             ((symbol-function 'haskell-process-queue-sync-request)
              (lambda (_process _request) ,reply)))
     ,@body))

(ert-deftest haskell-mode-find-def-accepts-ascii-quotes ()
  (should (equal '(library "base-4.18.0.0" "Data.List")
                 (haskell-commands-test-with-reply
                     "-- Defined in `base-4.18.0.0:Data.List'"
                   (haskell-mode-find-def "nub")))))

(ert-deftest haskell-mode-find-def-accepts-unicode-library-quotes ()
  (should (equal '(library "base-4.18.0.0" "Data.List")
                 (haskell-commands-test-with-reply
                     "-- Defined in ‘base-4.18.0.0:Data.List’"
                   (haskell-mode-find-def "nub")))))

(ert-deftest haskell-mode-find-def-accepts-unicode-module-quotes ()
  (should (equal '(module "Data.List")
                 (haskell-commands-test-with-reply
                     "-- Defined in ‘Data.List’"
                   (haskell-mode-find-def "nub")))))

(ert-deftest haskell-mode-find-def-rejects-invalid-input ()
  (should-not (haskell-mode-find-def nil))
  (should-not (haskell-commands-test-with-reply "not a definition"
                (haskell-mode-find-def "nub"))))

;;; haskell-commands-tests.el ends here
