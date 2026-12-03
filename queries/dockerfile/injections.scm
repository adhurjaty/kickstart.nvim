; Overrides nvim-treesitter's dockerfile injections. Upstream injects each
; shell_fragment with injection.combined, which glues fragments from every RUN
; together without separators (e.g. "done" + "NODE_EXTRA_CA_CERTS=..." becomes
; one word), so bash nodes span the gaps and paint comments/ENV lines.
; Injecting the whole shell_command keeps each RUN separate, and bash itself
; understands the backslash line continuations.
((comment) @injection.content
  (#set! injection.language "comment"))

((shell_command) @injection.content
  (#set! injection.language "bash")
  (#set! injection.include-children))

((run_instruction
  (heredoc_block) @injection.content)
  (#set! injection.language "bash")
  (#set! injection.include-children))
