version 1.0
# Utility task to download raw BAM files from remote URLs.
task download_bam {
  input {
    String bam_url
  }

  command {
    curl -L -o input.bam ~{bam_url}
  }

  output {
    File bam = "input.bam"
  }

  runtime {
    docker: "google/cloud-sdk:529.0.0"
    cpu: 2
    memory: "4G"
    disks: "local-disk 200 SSD"
  }
}

workflow download_bam_workflow {
  input {
    String bam_url
  }

  call download_bam {
    input:
      bam_url = bam_url
  }

  output {
    File bam = download_bam.bam
  }
}