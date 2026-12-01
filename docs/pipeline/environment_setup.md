# Environment Setup

Project: Healthcare Access Intelligence Platform, data acquisition (`ayc-data-acquisition`)
Prepared by: Lily Ngoc Bui, Data Acquisition Engineer, Data Science Department, AYC IT Healthcare
Last updated: 2026-11-13

This file explains how to rebuild the Python environment for the data acquisition work on a new computer.

## Environment summary

| Item | Value |
| --- | --- |
| Operating system | Windows |
| Editor | Visual Studio Code |
| Python version | 3.13.3 |
| Virtual environment | `.venv` inside the project folder |
| Packages | requests, pandas, pytest, ruff, ipykernel |
| Exact versions | Listed in `requirements.txt` |
| Version control | Local Git repository. `data/raw/` and `.venv/` are excluded with `.gitignore`. |

## Setup steps for a teammate

1. Install Python 3.13.3 and Visual Studio Code.
2. Get the project folder (`ayc-data-acquisition`) and open a terminal in it.
3. Create the virtual environment:

   ```
   python -m venv .venv
   ```

4. Activate it.

   PowerShell (the default terminal in VS Code):

   ```
   .venv\Scripts\Activate.ps1
   ```

   Command Prompt:

   ```
   .venv\Scripts\activate.bat
   ```

   When it works, `(.venv)` appears at the start of the terminal line.

5. Install the packages:

   ```
   pip install -r requirements.txt
   ```

6. Check the setup:

   ```
   python --version
   ```

   It should print `Python 3.13.3`.

### If PowerShell blocks the activation script

PowerShell may say that running scripts is disabled. This is a one-time fix for your own user account:

```
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Or switch the VS Code terminal to Command Prompt and use the `.bat` command above.

## Using the environment

- **Terminal:** activate `.venv` before running any script. Run scripts from the project root.
- **Notebooks:** in VS Code, select the `.venv` kernel at the top right of the notebook. The terminal and the notebook can use different Python installations, so check both.
- **Tests:** `python -m pytest`. There are no test files yet, so pytest reports `collected 0 items`.
- **Code style check:** `ruff check .`

## Adding or changing packages

1. Activate `.venv`.
2. Install the package with `pip install <package>`.
3. Update the package list:

   ```
   pip freeze > requirements.txt
   ```

4. Add a line to this file saying what the package is for.

Do not add libraries that the current task does not need.

## Project layout

The layout follows the department Shared Directory Guide (`00_README`).

| Folder | Purpose |
| --- | --- |
| `data/raw/` | Original downloads, never edited |
| `data/processed/` | Cleaned or transformed files, including working copies of unzipped data |
| `data/reference/` | Dataset registries, data dictionaries, and geographic reference files |
| `data/metadata/` | Download log written by the ingestion script (an addition to the department layout) |
| `notebooks/` | Jupyter notebooks |
| `src/ingestion/` | Scripts for downloading data |
| `documentation/` | Technical documentation such as this file |

Other department folders (`src/cleaning/`, `src/geospatial/`, `src/analysis/`, `src/database/`, `visualizations/`, `reports/`) are created when there is something to put in them.

## Known gaps

- No automated tests have been written yet.
- Shapefiles from Census TIGER/Line can be listed with Python's standard library, but reading their shapes would need a geospatial library. None is installed. If one is added, record it in `requirements.txt` and in this file.