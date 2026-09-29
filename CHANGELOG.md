## [0.1.0]

First version. Per-citation offline archive of NASA Technical Reports Server documents, built on [dl-core](https://github.com/xoengineering/dl-core).

- Accepts NTRS IDs and ntrs.nasa.gov citation, API, and download URLs.
- Saves each file NTRS lists, its plaintext when NTRS has it, NTRS's citation record verbatim, and four sidecar metadata files. Authors carry their organizations as affiliations.
- Layout: `YYYY/MM/DD/<subject>/<ntrs-id>-<slug>/`.
- Archives only citations marked public with files to download. Others raise `NTRS::Downloader::NotAvailable`. Unknown IDs raise `NTRS::Downloader::PaperNotFound`.
- The README quotes NASA's expectation that copies of withdrawn documents be removed. `ntrs-dl` never deletes anything, so that is left to the user.
