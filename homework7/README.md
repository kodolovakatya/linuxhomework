# Homework 7

Nextflow pipeline for paired-end FASTQ files.

## Requirements

- Nextflow
- FastQC
- MultiQC
- BWA-MEM2
- Samtools

## Pipeline steps

1. Quality control with FastQC.
2. MultiQC report.
3. Reference genome indexing.
4. Alignment with BWA-MEM2.
5. BAM filtering by MAPQ.
6. Indexing filtered BAM files.

## Usage

nextflow run main.nf --samplesheet samplesheet.csv --reference data/reference.fasta --results_dir results --min_mapq 20

## Test data

The data directory contains synthetic paired-end FASTQ
files for two samples and a reference FASTA file.

## Results

The results directory contains quality control reports,
reference index, BAM files, filtered BAM files and indexes.
