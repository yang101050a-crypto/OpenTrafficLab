# OpenTrafficLab Stage 3 Section_001 snapshots

Local-only archival branch for historical isolated development code.
These files are source snapshots, not a production multi-Section interface and not validated for direct execution from this archive.

Stages preserved: P-1, P-3 failure, P-3R repair, P-4A initial failure and repair, P-4B parse and map-path snapshots, P-4B real-run post-processing failure, and P-4B-R offline recovery.

The pinned group simulator is an external dependency only: Sirius170/TwoStageIntersectionSimulation at commit 89244ed69813172b51ebede62f01b97b69c5da97. Its source, map data, visual assets, helper files, and nested Git metadata are not included.
The formal CPO-DE optimizer is referenced by path and source hash in the stage manifest; it is not copied.

Logs, CSV, MAT, preferences, process temporary files, and generated outputs remain in their original isolated directories. See Evidence_Index.md for local root aliases, relative paths, and hashes.

Manifest event dates describe the original experiments. Git author and commit dates are the actual dates when this archive was created; no historical dates are backdated.
