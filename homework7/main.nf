#!/usr/bin/env nextflow

params.samplesheet = "samplesheet.csv"
params.reference = "data/reference.fasta"
params.results_dir = "results"
params.min_mapq = 20

process FASTQC {
    publishDir "${params.results_dir}/fastqc", mode: 'copy'

    input:
    tuple val(sample), path(read1), path(read2)

    output:
    path "${sample}_fastqc"

    script:
    """
    mkdir ${sample}_fastqc
    fastqc --outdir ${sample}_fastqc "$read1" "$read2"
    """
}

process MULTIQC {
    publishDir "${params.results_dir}/multiqc", mode: 'copy'

    input:
    path reports

    output:
    path "multiqc_report.html"
    path "multiqc_data"

    script:
    """
    multiqc .
    """
}

process BWA_INDEX {
    publishDir "${params.results_dir}", mode: 'copy'

    input:
    path reference

    output:
    path "index"

    script:
    """
    mkdir index
    bwa-mem2 index -p index/reference "$reference"
    """
}

process ALIGN {
    publishDir "${params.results_dir}/bam", mode: 'copy'

    input:
    tuple val(sample), path(read1), path(read2)
    path index_dir

    output:
    tuple val(sample), path("${sample}.bam")

    script:
    """
    set -o pipefail
    bwa-mem2 mem -t 2 ${index_dir}/reference "$read1" "$read2" |
        samtools sort -o ${sample}.bam
    """
}

process FILTER {
    publishDir "${params.results_dir}/filtered", mode: 'copy'

    input:
    tuple val(sample), path(bam)

    output:
    tuple val(sample), path("${sample}_filtered.bam")

    script:
    """
    samtools view -b -q ${params.min_mapq} "$bam" \
        -o ${sample}_filtered.bam
    """
}

process BAM_INDEX {
    publishDir "${params.results_dir}/filtered", mode: 'copy'

    input:
    tuple val(sample), path(bam)

    output:
    path "${sample}_filtered.bam.bai"

    script:
    """
    samtools index "$bam"
    """
}

workflow {
    samples = Channel.fromPath(params.samplesheet)
        .splitCsv(header: true)
        .map { row ->
            tuple(row.sample,
                  file(row.fastq_1),
                  file(row.fastq_2))
        }

    FASTQC(samples)
    MULTIQC(FASTQC.out.collect())

    BWA_INDEX(file(params.reference))
    ALIGN(samples, BWA_INDEX.out)
    FILTER(ALIGN.out)
    BAM_INDEX(FILTER.out)
}
