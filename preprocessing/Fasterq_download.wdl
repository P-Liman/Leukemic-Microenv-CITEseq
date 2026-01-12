version 1.0

# Download and convert SRA data to compressed FastQ format.

workflow fasterq_download {
  input {
    String srr_id
  }

  call dump_sra_fastq {
    input:
      srr_id = srr_id
  }

  output {
    Array[File] fastqs = dump_sra_fastq.fastqs_gz
  }
}

task dump_sra_fastq {
  input {
    String srr_id
  }

  command {
    fasterq-dump ~{srr_id} --split-files -O .
    
    # Gzip with minimal compression (level 2) and overwrite originals
    for f in *.fastq; do gzip -2 -f "$f"; done
  }

  output {
    Array[File] fastqs_gz = glob("*.fastq.gz")
  }

  runtime {
    docker: "pegi3s/sratoolkit@sha256:e77a1413bdf92dcc92f3fde1de9b27d501e02a79016f940c914b15c07d054606"
    cpu: 4
    memory: "16 GB"
    bootDiskSizeGb: 600
    disks: "local-disk 600 HDD"
    preemptible: 5
  }
}