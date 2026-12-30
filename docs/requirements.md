<!-- markdownlint-disable MD013 --><!-- Tables cannot be split up over lines, hence will break 80 characters per line -->

# Requirements

These are the requirements of babette.
The status of a requirement is 'Done' or 'To do'.
Its proof links to the proof that it is done, or to where its progress can be followed.

## 1. Requirements

The requirements of these requirements.

| ID | Requirement | Status | Proof |
| ---- | ------------- | -------- | ------- |
| R1.1 | All requirements are kept in `docs/requirements.md`, in a table for each section | Done | [1](https://github.com/ropensci/babette/blob/main/docs/requirements.md) |
| R1.1.1 | A table of requirements has the columns 'ID' (such as `R1.1`), 'Requirement' (its text), 'Status' and 'Proof' | Done | [1](#1-requirements) |
| R1.1.2 | The status of a requirement is 'Done' or 'To do' | Done | [1](#1-requirements) |
| R1.1.3 | The 'Proof' column links to one or more pieces of proof that the requirement is done, such as a test, a CI script or a GitHub issue that has been closed with success | Done | [1](#1-requirements) |
| R1.1.4 | The pieces of proof are numbered, e.g. '1, 2, 3' | Done | [1](#1-requirements) |
| R1.2 | Each requirement has a number, `Ra.b`, where `a` is its section and `b` its place in the section (and `Ra.b.c` for a part of a requirement) | Done | [1](#1-requirements) |
| R1.3 | The section headings are numbered successively, starting at 1, such as '1. Requirements' | Done | [1](#2-code-coverage) |

## 2. Code coverage

| ID | Requirement | Status | Proof |
| ---- | ------------- | -------- | ------- |
| R2.1 | babette has 100% code coverage | To do | [1](https://app.codecov.io/github/ropensci/babette) |
