# Accessibility test plan (WCAG 2.1 AA / Section 508-oriented)

This is an implementation and test plan, not a certification or conformance report.

## Manual keyboard checks
- Use Tab and Shift+Tab to move through all interactive controls.
- Confirm focus is always visible and follows a logical order.
- Activate the form button using Enter and Space.
- Confirm the skip link appears on focus and moves focus to main content.
- Confirm no keyboard trap exists.

## Screen-reader checks
Use a supported screen reader in the target environment (for example NVDA or JAWS):
- Verify page title, landmarks, headings, form label and help text.
- Verify table caption, column headers, and row values.
- Verify the result status is announced after a search.
- Verify status meaning is available as text and not color alone.

## WCAG 2.1 AA areas to review
- 1.1.1 Non-text Content (where images/icons are added).
- 1.3.1 Info and Relationships.
- 1.4.3 Contrast (Minimum).
- 1.4.11 Non-text Contrast.
- 2.1.1 Keyboard and 2.1.2 No Keyboard Trap.
- 2.4.3 Focus Order, 2.4.7 Focus Visible.
- 3.3.1 Error Identification and 3.3.2 Labels or Instructions.
- 4.1.2 Name, Role, Value and 4.1.3 Status Messages.

## axe testing
1. Install axe DevTools browser extension or add `@axe-core/react` in a development-only setup.
2. Scan each route and state (initial, loading, empty, populated, validation error).
3. Fix violations and document rule ID, impact, element, remediation and retest result.
4. Save dated screenshots/exported results from your actual scan.

## Section 508
Map applicable WCAG 2.1 A/AA criteria to the Revised 508 Standards for the deployment context.
Have the responsible accessibility team perform the formal assessment. Do not claim compliance
based only on this checklist.
