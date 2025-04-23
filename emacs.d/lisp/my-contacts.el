(defun my/build-contact-item (template-string contact-property)
  (if-let ((stuff (org-entry-get nil contact-property)))
      (concat (format template-string stuff) "\n")
    ""))

(defun my/vcard ()
  "Create a .vcf file containing all contact information."
  (interactive)
  (write-region
   (string-join
    (org-map-entries
     (lambda ()
       (string-join
        `("BEGIN:VCARD\nVERSION:2.1\n"
          ,(format "UID:urn:uuid:%s\n" (org-id-get nil t))
          ,(my/build-contact-item "FN:%s" "ITEM")
          ,(my/build-contact-item "TEL;CELL:%s" "PHONE")
          ,(my/build-contact-item "EMAIL:%s" "EMAIL")
          ,(my/build-contact-item "ORG:%s" "GROUP")
          ,(my/build-contact-item "ADR;HOME:;;%s" "ADDRESS_HOME")
          ,(my/build-contact-item "ADR;WORK:;;%s" "ADDRESS_WORK")
          ,(format "REV:%s\n" (format-time-string "%Y-%m-%dT%T"))
          "END:VCARD")
        ""))
     "LEVEL=1")
    "\n")
   nil
   (read-file-name
    "Where to save the .vcf file?"
    "~/Documents/"
    "contacts.vcf")))
