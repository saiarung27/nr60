# Goal
Keep Proposition 2 and Section 6 and prove their claims in Lean. Assess the three open questions.
# Done
Proposition 2 fixed_count now compiles in NR60/Moments.lean with the checked kernel recurrence.
Base 7572c72 passed all existing checks. Layouts.lean compiles for 4(a,b,c).
Moments.lean compiles through parity and both moment identities for Proposition 2.
# Next
Explicit no64 corollary added. Verify all printed dependencies.
Extend audit/Axioms.lean and audit/Replay.lean, refresh checksums, run bash audit/verify.sh.
# Broken or unsure
Audit references still need updating. No stronger bound or uniqueness claim verified yet.
Leave main and paper untouched. External review and physical captures are outstanding.
