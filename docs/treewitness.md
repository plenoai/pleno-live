Run `bash .github/scripts/local-run.sh run` after committing the proposed changes.
The command checks the committed tree in a clean temporary checkout and writes
`.github/local-runs/quality` only when the local quality suite succeeds.
Commit the receipt with a verified signature and include it in the pull request.
If merging changes the tested tree, rerun the suite on the integrated candidate.

On main, confirm the official Treewitness App (ID 6070083) reports
`Treewitness / local-quality` success on the resulting commit SHA.
