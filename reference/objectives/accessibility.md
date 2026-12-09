---
objective: accessibility
severity_default: medium
---
# Objective: Accessibility (a11y)

## Intent
Make the UI usable by everyone, including keyboard and assistive-technology users. Applies to
**frontend / UI** projects (web, mobile); skip for pure backend services.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| A11Y-01 | Image without text alternative | `img`/media with no alt/description | HIGH | Invisible to screen readers | Add meaningful alt text (empty alt for decorative) |
| A11Y-02 | Form control without label | Input/select/textarea with no associated label | HIGH | Unusable with assistive tech | Associate a label (for/id or aria-label) |
| A11Y-03 | Insufficient color contrast | Text/background contrast below WCAG AA | MEDIUM | Unreadable for low vision | Meet the contrast ratio |
| A11Y-04 | Non-semantic / missing ARIA | `div`/`span` used as buttons/links; no roles | MEDIUM | No semantics for AT | Use semantic elements or correct ARIA roles |
| A11Y-05 | Not keyboard operable | Interactive elements unreachable/operable by keyboard; focus traps | HIGH | Keyboard users blocked | Ensure tab order + keyboard handlers |
| A11Y-06 | Missing document structure | No landmarks/headings order; missing `lang` | LOW | Hard to navigate | Add landmarks, heading order, lang |
| A11Y-07 | No visible focus indicator | Focus styles removed/absent | MEDIUM | Keyboard users lose their place | Provide a visible focus state |
| A11Y-08 | Media without captions/transcript | Audio/video with no captions/transcript | MEDIUM | Excludes deaf/HoH users | Add captions/transcripts |
| A11Y-09 | Dynamic updates not announced | Live content changes with no ARIA live region | LOW | AT users miss updates | Use aria-live for dynamic regions |

## Notes
- Skip this pack for backend-only projects.
- Automated checks catch a subset; note that manual/AT testing is still needed for full coverage.
