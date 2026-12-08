module

public meta import VersoSlides
public meta import Verso.Doc.Elab

open Lean Verso Doc Elab ArgParse

/-! The `animation` role: an HTML animation from `static/` shown on a slide.

`{animation "editor-demo.html"}[An editor in which …]` shows `editor-demo.html` in an iframe that
reveal.js loads when the slide is shown, so the animation restarts on each visit. The text is the
iframe's title, for screen readers, like the alt text of `{image}`. The PDF export
(`slides-pdf.mjs`) prints one still of the animation, linked to its slide in the online deck. -/

/-- The online deck, which the PDF links animations to. -/
public meta def onlineDeck : String :=
  "https://kim-em.github.io/SF-Lean-Meetup-20261208/"

public meta structure AnimationArgs where
  /-- The animation's file in `static/`, copied next to the deck by `Main.lean`. -/
  src : String

section
variable [Monad m] [MonadInfoTree m] [MonadResolveName m] [MonadEnv m] [MonadError m]
  [MonadLiftT CoreM m] [MonadLog m] [AddMessageContext m] [MonadOptions m]

public meta instance : FromArgs AnimationArgs m where
  fromArgs := AnimationArgs.mk <$> .positional `src .string
end

@[role]
public meta def animation : RoleExpanderOf AnimationArgs
  | args, stxs => do
    let mut parts : Array String := #[]
    for stx in stxs do
      match InlineView.of stx with
      | some (.text t) => parts := parts.push t.getVersoText.trimAscii.copy
      | some (.linebreak _) => continue
      | _ => logErrorAt stx "animation description must be plain text"
    let title := " ".intercalate parts.toList
    let esc (s : String) : String :=
      ((((s.replace "&" "&amp;").replace "\"" "&quot;").replace "<" "&lt;").replace ">" "&gt;")
    let html := Lean.Html.raw <|
      s!"<span class=\"editor-demo-frame\"><iframe class=\"editor-demo\" data-src=\"{esc args.src}\" " ++
      s!"data-online-deck=\"{onlineDeck}\" tabindex=\"-1\" title=\"{esc title}\"></iframe></span>"
    ``(Verso.Doc.Inline.other (VersoSlides.InlineExt.ofHtml $(quote html)) #[])
