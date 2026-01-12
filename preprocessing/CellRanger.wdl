version 1.0

# Generate CITE-seq count matrices using CellRanger pipeline.

workflow cellranger_citeseq_pipeline {
  input {
    Array[File] fastq_files
    String sample_id
    File transcriptome_ref
    File feature_ref
    String cellranger_version = "9.0.0"
    File libraries_csv
  }

  call cellranger_count {
    input:
      fastq_files = fastq_files,
      sample_id = sample_id,
      transcriptome_ref = transcriptome_ref,
      feature_ref = feature_ref,
      cellranger_version = cellranger_version,
      libraries_csv = libraries_csv
  }

  output {
    File web_summary = cellranger_count.web_summary
    File metrics_summary = cellranger_count.metrics_summary
    File filtered_matrix = cellranger_count.filtered_matrix
    File raw_matrix = cellranger_count.raw_matrix
    File molecule_info = cellranger_count.molecule_info
    File feature_reference = cellranger_count.feature_reference
  }
}

task cellranger_count {
  input {
    Array[File] fastq_files
    String sample_id
    File transcriptome_ref
    File feature_ref
    String cellranger_version
    File libraries_csv
  }

  command <<<
    set -eo pipefail
    
    # Organize inputs
    mkdir -p input_fastqs
    for f in ~{sep=' ' fastq_files}; do
      cp "$f" ./input_fastqs/
    done
    
    mkdir -p refdata
    cp ~{transcriptome_ref} ./refdata/ref.tar.gz
    tar -xzvf ./refdata/ref.tar.gz -C ./refdata/ --strip-components=1
    
    cp ~{libraries_csv} ./libraries.csv
    
    # Run CellRanger
    cellranger count \
      --id=~{sample_id} \
      --libraries=./libraries.csv \
      --transcriptome=./refdata \
      --create-bam=false \
      --feature-ref=~{feature_ref}
  >>>

  runtime {
    docker: "litd/docker-cellranger:v9.0.0"
    memory: "120G"
    cpu: 32
    disks: "local-disk 1200 SSD"
    preemptible: 5
  }

  output {
    File web_summary = "~{sample_id}/outs/web_summary.html"
    File metrics_summary = "~{sample_id}/outs/metrics_summary.csv"
    File filtered_matrix = "~{sample_id}/outs/filtered_feature_bc_matrix.h5"
    File raw_matrix = "~{sample_id}/outs/raw_feature_bc_matrix.h5"
    File molecule_info = "~{sample_id}/outs/molecule_info.h5"
    File feature_reference = "~{sample_id}/outs/feature_reference.csv"
  }
}