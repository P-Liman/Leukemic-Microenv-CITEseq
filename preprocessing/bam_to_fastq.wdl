version 1.0

#Converting 10x Genomics BAM files to FASTQ format using CellRanger.

task bamtofastq {
  input {
    File bam_file
  }
  
  command <<<
    set -e
    echo "bam_file is: '~{bam_file}'"
    echo "Listing directory containing bam_file:"
    ls -l $(dirname "~{bam_file}")
    
    cp ~{bam_file} input.bam
    
    # Run cellranger
    cellranger bamtofastq --nthreads=8 input.bam fastq_output --reads-per-fastq=1000000000
    
    mkdir -p collected_fastqs collected_fastqs_flat
    
    find fastq_output -type f -name 'bamtofastq_*.fastq.gz' | while read -r f; do
      # Relative path without leading "./"
      rel=$(echo "${f}" | sed 's@^\./@@')
      dirpart=$(dirname "${rel}")
      base=$(basename "${f}")
      
      # Create directory structure (preserve original path)
      mkdir -p "collected_fastqs/${dirpart}"
      cp "${f}" "collected_fastqs/${dirpart}/${base}"
      
      # Prepare flat name - replace '/' with '_' (if no dirpart -> 'root')
      if [ "${dirpart}" = "." ] || [ -z "${dirpart}" ]; then
        flatdir="root"
      else
        flatdir=$(echo "${dirpart}" | sed 's@/@_@g')
      fi
      cp "${f}" "collected_fastqs_flat/${flatdir}_${base}"
    done
    
    tar -czf collected_fastqs.tar.gz collected_fastqs
  >>>

  output {
    Array[File] fastq_files = glob("collected_fastqs_flat/*.fastq.gz")
    File fastq_tar = "collected_fastqs.tar.gz"
  }

  runtime {
    docker: "litd/docker-cellranger:v9.0.0"
    cpu: 8
    memory: "32G"
    disks: "local-disk 600 SSD"
    preemptible: 5
  }
}

workflow run_bamtofastq {
  input {
    File bam_file
  }

  call bamtofastq {
    input: bam_file = bam_file
  }

  output {
    Array[File] fastq_files = bamtofastq.fastq_files
    File fastq_tar = bamtofastq.fastq_tar
  }
}