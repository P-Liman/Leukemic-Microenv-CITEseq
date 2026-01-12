# Integrated Multi-Omic Analysis of Acute Myeloid Leukemia

This repository contains the source code and computational workflow for the multi-modal single-cell analysis of AML patients, integrating CITE-seq data.

## Workflow Architecture


### 1. Upstream Preprocessing
Raw sequencing data processing, format conversion, and initial noise removal were performed using WDL-based pipelines and command-line scripts. These files are located in the `preprocessing/` directory:

* **Data Retrieval:** `bam_download.wdl` and `Fasterq_download.wdl` — Retrieval of raw sequencing data from remote repositories (SRA/BAM).
* **Format Conversion:** `bam_to_fastq.wdl` — Conversion of 10x Genomics BAM files to FASTQ format.
* **Quantification:** `CellRanger.wdl` — Mapping and counting using the CellRanger pipeline.
* **Noise Removal:** `CellBender.txt` — Command-line parameters used for ambient RNA removal and empty droplet filtering.

### 2. Downstream Analysis
The analytical pipeline consists of sequential Jupyter notebooks. The output of one notebook serves as the input for the next.

| Notebook | Description |
| :--- | :--- |
| `quality_control.ipynb` | Initial quality control of raw count matrices, assessment of CellBender outputs, and filtering of low-quality cells. |
| `01-train-test-division.ipynb` | Preparation of raw multi-modal data, implementation of an 80/20 train-test split and HVG calculation masked on the test set. |
| `02-totalvi-on-all-cells.ipynb` | Joint RNA-protein integration via TotalVI (training set) and projection of the test set using scArches transfer learning. |
| `03-xgboost-classification.ipynb` | Construction of an XGBoost classifier to distinguish Leukemic from Healthy cells using denoised and latent features. |
| `04-subseting-to-leukemic-cells.ipynb` | Retrieval of raw counts for classified leukemic cells and definition of the final cohort for downstream analysis. |
| `05-totalvi-on-leukemic-cells-and-patients-division.ipynb` | Patient stratification into biological subgroups based on cellular composition. |
| `06-hvg-on-patient-type-subsets.ipynb` | Partitioning of the integrated dataset into discrete subsets per patient group to generate master files for R analysis. |
| `07-transcriptomics-between-patient-types.ipynb` | Pseudobulk differential expression (Limma-Voom), TF activity (decoupleR), and pathway analysis (PROGENy). |
| `08-totalvi-per-patient-type.ipynb` | Subgroup-specific TotalVI integration to describe the Primitive and Mature differentiation states. |
| `09-transcriptomics-between-primitive-and-mature.ipynb` | Characterization of the Primitive-to-Mature transition via paired differential expression (Limma-Voom). |
| `10-cellchat-preprocessing.ipynb` | Construction of patient-matched objects containing classified leukemic cells and healthy TME cells. |
| `11-cellchat-analysis.ipynb` | Quantification of intercellular communication networks and ligand-receptor probabilities using CellChat. |
| `12-cellchat-visualization-based-on-patient-type.ipynb` | Identification of NMF-based latent communication patterns and ligand-receptor pairs. |
| `13-cellchat-comparison-between-patient-types.ipynb` | Comparative analysis of signaling dynamics and information flow shifts across patient subgroups. |
| `14-hvg-on-leukemic-cells-and-tme-cells.ipynb` | Calculation of HVGs across the joint dataset (Leukemic + TME) for downstream integration. |
| `15-totalvi-leukemic-cells-and-healthy-tme-cells.ipynb` | TotalVI modeling of leukemic and healthy TME cells to quantify surface protein markers. |
| `16-preprocessing-of-bulk-rna-seq-data.ipynb` | Harmonization and log-transformation of bulk RNA-seq data from TCGA-LAML and OHSU cohorts. |
| `17-bulk-rna-seq-data-analysis.ipynb` | Projection of single-cell signatures onto bulk cohorts for survival analysis and drug response correlation. |

## Data Availability

To facilitate reproducibility, the raw input data and intermediate processed files are archived on Zenodo.

* **Integrated Dataset:** [10.5281/zenodo.18224353](https://doi.org/10.5281/zenodo.18224353)
* **Raw Data Sources:**
    * **CITE-seq:** GEO Accessions GSE185381, GSE195471, and GSE232559.
    * **Additional Data:** Reference dataset obtained from Beneyto-Calabuig et al. (*Cell Stem Cell*, 2023).
    * **Bulk RNA-seq:** TCGA-LAML (GDC Portal), OHSU Beat AML (Vizome).

## Usage & Requirements

The analysis was performed using **Python (v3.11)** and **R (v4.4.0)**. The complete list of libraries and specific versions used in this study is provided in the following files:

* **Python:** `requirements.txt`
* **R:** `renv.lock` (managed via `renv`)

**Note:** Each notebook contains a configuration cell at the beginning to define input/output directories. The code supports path toggles for local or cloud execution.
