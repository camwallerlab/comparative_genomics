# Introduction
Omics methodologies often produce high-volume data that requires downstream analyses to make sense of it. When dealing with model organisms for which there is a high-quality genome or proteome, the downstream analyses are relatively straightforward, the user simply needs to download the corresponding data files, be it annotations, structures, pop-gen data, etc. However, if the user is working with non-model organisms for which there is not an available genome, or a database from which additional information can be obtained, the typical approach is to borrow information from closely related organisms.

The following sections describe simple procedures for obtaining one-to-one matches between related organisms.

# Requirements

All the requirements mentioned here are already installed in our lab, however, other users can still follow these instructions adapting the commands to their needs (i.e. SLURM settings, module names, etc.)

## Hardware

Most of the programs listed below can make use of parallelisation, thus, having more than eight available cores is recommended. Most programs listed below have a relatively low memory footprint, thus, 16 Gb or more should be enough to produce meaningful results in a reasonable time. None of the programs listed below makes use of GPU, thus, having a GPU makes no difference whatsoever. An important aspect to consider is that the run-times for most of the programs listed below do not scale up linearly with the number of species being processed, additionally, the software listed below tends to scale up exponentially with the size of the genomes/proteomes to be compared. In simple terms, the higher the specs of the hardware, the shorter the run-time.

## Software

The protocols shown below have been tested in Ubuntu 26.04 using x86_64 processors, however, they should work well in MacOS. The protocols have not been tested in Windows and most-likely they would not work there anyway.

The following programs need to be installed and available in the user's $PATH variable.
The installation of the programs is beyond the scope of this document, simply follow the installation instructions in each of the repositories listed below, or ask your system administrator to install the programs for you.

- [NCBI BLAST](https://ftp.ncbi.nlm.nih.gov/blast/executables/blast+/LATEST/)
- [Diamond](https://github.com/bbuchfink/diamond)
- [OrthoFinder 2.5.5](https://github.com/davidemms/OrthoFinder/releases/tag/2.5.5)(and dependencies thereafter)
- [MCScanX](https://github.com/wyp1125/MCScanX)
- [OrthoPrep](https://github.com/vflorelo/OrthoPrep)(and dependencies thereafter)
- [OrthoCode](https://github.com/vflorelo/OrthoCode)(and dependencies thereafter)

> If you're a member of the Waller lab, simply load the corresponding modules
> ```bash
> module load blast diamond OrthoFinder/2.5.5 MCScanX OrthoPrep OrthoCode
> ```

## Data

The genomes and proteomes used in this repo are publicly available (see the links below), for archiving purposes we keep a copy of these files [here](https://drive.google.com/drive/folders/1YzEGbOu6Hm4P5dfb_kBvaWqLboZwMs6R?usp=sharing).

|Species|Proteome|Genome|Annotations|
|:-----:|:------:|:----:|:---------:|
|*Plasmodium berghei* ANKA|[link](https://plasmodb.org/a/service/raw-files/release-72/PbergheiANKA/fasta/data/PlasmoDB-72_PbergheiANKA_AnnotatedProteins.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PbergheiANKA/fasta/data/PlasmoDB-72_PbergheiANKA_Genome.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PbergheiANKA/gff/data/PlasmoDB-72_PbergheiANKA.gff)|
|*Plasmodium falciparum* 3D7|[link](https://plasmodb.org/a/service/raw-files/release-72/Pfalciparum3D7/fasta/data/PlasmoDB-72_Pfalciparum3D7_AnnotatedProteins.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/Pfalciparum3D7/fasta/data/PlasmoDB-72_Pfalciparum3D7_Genome.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/Pfalciparum3D7/gff/data/PlasmoDB-72_Pfalciparum3D7.gff)|
|*Plasmodium knowlesi* A1H1|[link](https://plasmodb.org/a/service/raw-files/release-72/PknowlesiA1H1/fasta/data/PlasmoDB-72_PknowlesiA1H1_AnnotatedProteins.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PknowlesiA1H1/fasta/data/PlasmoDB-72_PknowlesiA1H1_Genome.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PknowlesiA1H1/gff/data/PlasmoDB-72_PknowlesiA1H1.gff)|
|*Plasmodium knowlesi* H|[link](https://plasmodb.org/a/service/raw-files/release-72/PknowlesiH/fasta/data/PlasmoDB-72_PknowlesiH_AnnotatedProteins.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PknowlesiH/fasta/data/PlasmoDB-72_PknowlesiH_Genome.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PknowlesiH/gff/data/PlasmoDB-72_PknowlesiH.gff)|
|*Plasmodium reichenowi* CDC|[link](https://plasmodb.org/a/service/raw-files/release-72/PreichenowiCDC/fasta/data/PlasmoDB-72_PreichenowiCDC_AnnotatedProteins.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PreichenowiCDC/fasta/data/PlasmoDB-72_PreichenowiCDC_Genome.fasta)|[link](https://plasmodb.org/a/service/raw-files/release-72/PreichenowiCDC/gff/data/PlasmoDB-72_PreichenowiCDC.gff)|
|*Toxoplasma gondii* ME49|[link](https://toxodb.org/a/service/raw-files/release-72/TgondiiME49/fasta/data/ToxoDB-72_TgondiiME49_AnnotatedProteins.fasta)|[link](https://toxodb.org/a/service/raw-files/release-72/TgondiiME49/fasta/data/ToxoDB-72_TgondiiME49_Genome.fasta)|[link](https://toxodb.org/a/service/raw-files/release-72/TgondiiME49/gff/data/ToxoDB-72_TgondiiME49.gff)|
|*Toxoplasma gondii* RH88|[link](https://toxodb.org/a/service/raw-files/release-72/TgondiiRH88/fasta/data/ToxoDB-72_TgondiiRH88_AnnotatedProteins.fasta)|[link](https://toxodb.org/a/service/raw-files/release-72/TgondiiRH88/fasta/data/ToxoDB-72_TgondiiRH88_Genome.fasta)|[link](https://toxodb.org/a/service/raw-files/release-72/TgondiiRH88/gff/data/ToxoDB-72_TgondiiRH88.gff)|
|*Perkinsus chesapeaki* ATCC 50807|[link](https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/978/019/755/GCA_978019755.1_chesapeaki/GCA_978019755.1_chesapeaki_protein.faa.gz)|[link](https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/978/019/755/GCA_978019755.1_chesapeaki/GCA_978019755.1_chesapeaki_genomic.fna.gz)|[link](https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/978/019/755/GCA_978019755.1_chesapeaki/GCA_978019755.1_chesapeaki_genomic.gff.gz)|

# Test cases

## Data preparation
Before conducting any type of analysis the user needs to be familiarised with the concepts of protein-level, transcript-level and gene-level.

Let's suppose a hypothetical gene, PF3D7_0100100, consisting of five exons, of which exons 3, 4 and five are protein coding, while exons 1 and 2 are regulatory. In this toy example, the organism produces two distinct isoforms, T1 containing exons 1, 3, 4 and 5, and T2 containing exons 2, 3, 4 and 5. While the transcript isoforms are different from one another, the protein sequences produced by T1 and T2 are identical.

![Levels](images/levels.png)

The toy example above, however simple, has significant consequences in the way we obtain and interpret the results from different technologies. The user can readily distinguish (and quantify) isoforms T1 and T2 by means of RNA-Seq, however, it is impossible to distinguish proteins from T1 and T2 using mass spectrometry, essentially because they are the same protein, except they have different accession numbers.

From a functional point of view it makes sense to perform analysis at the protein or transcript level, however, for the purposes of comparative genomics we need to keep the data only at the gene level. One of the main reasons for conducting gene-level analyses is to prevent artifical inflation of metrics associated with the isoforms.

Let's suppose two organisms having a single copy of a gene each, however, organism "A" produces 3 isoforms and organism "B" produces a single isoform. If we conduct an orthology analysis at the transcript or protein levels, we would be wrongly concluding that organism "A" had a gene-family expansion. If on the other hand, we conduct a synteny-based analysis at the transcript or protein levels, we would wrongly conclude that organism "A" had two tandem duplications.

To solve that problem, it is strongly recommended to remove isoforms from the data before conducting any analysis. This can be time consuming since the annotations are not always intuitively indicative of what is a main or a secondary isoform. Please refer to the [data cleaning]("data_cleaning.md") section for more information.

## Directory layout

For this tutorial we need a directory with the following layout:
```
├── orthology_tutorial
│   ├── 00_src_files
│   ├── 01_cleaning
│   └── 02_working_directory
│       └── seqs
└── synteny_tutorial
    ├── 00_src_files
    ├── 01_cleaning
    └── 02_working_directory
```

We can create the layout by running the following:
```bash
mkdir -p ${HOME}/comparative_genomics/orthology_tutorial/00_src_files
mkdir -p ${HOME}/comparative_genomics/orthology_tutorial/01_cleaning
mkdir -p ${HOME}/comparative_genomics/orthology_tutorial/02_working_directory/seqs
mkdir -p ${HOME}/comparative_genomics/synteny_tutorial/00_src_files
mkdir -p ${HOME}/comparative_genomics/synteny_tutorial/01_cleaning
mkdir -p ${HOME}/comparative_genomics/synteny_tutorial/02_working_directory
```

For the synteny tutorial we need the annotation files in gff format, and the amino acid sequences in fasta format, such files should be placed in the 00_src_files which serves as a backup in case we need to start again.

For the orthology tutorial we need the amino acid sequences in fasta format, such files should be placed in the 00_src_files which serves as a backup in case we need to start again.

## Synteny-based one-to-one orthologues

One of the main problems associated with orthology based comparisons is the many-to-many orthologues in which two organisms have paralogues for the same gene, in such a scenario, we could find something like this:

|Orthogroup|Species A|Species B|
|:--------:|:-------:|:-------:|
|OG0001|Gene_A1,Gene_A2,Gene_A3|Gene_B1,Gene_B2,Gene_B3,Gene_B4,Gene_B5|

Ideally one would expect the following:
|Species A|Species B|
|:-------:|:-------:|
|Gene_A1  |Gene_B1  |
|Gene_A2  |Gene_B2  |
|Gene_A3  |Gene_B3  |
|         |Gene_B4  |
|         |Gene_B5  |

However, it is not immediately clear (nor is it correct) to assume a one-to-one correspondence between the two sets of paralogues. One potential solution to this problem is to conduct a synteny based analysis.

### Requirements
Before conducting any type of analysis, the user needs to consider the following:
- Synteny works best when comparing closely related organisms, i.e. different strains from the same species
- The number of comparisons should be small, i.e. no more than 3 organisms in an all-vs-all fashion

or

- Having a reference genome and then conducting any number of coparisons against the reference
- The compared organisms need to have an annotated genome
- Ideally, the genomes should not be too fragmented

For this purpose we will compare the genomes of Plasmodium knowlesi strains A1H1 and H.

### Data pre-processing
MCScanX detects collinear blocks in two genomes if the order of a group of genes in one species is maintained in the other species. Under the hood, MCScanX essentially integrates the gene coordinates present in the annotation files with the sequence similarity output produced by BLAST.

The first step is then to obtain the coordinates of the protein coding genes from the annotation files. This can be achieved by running the following commands.

```bash
cd ${HOME}/comparative_genomics/synteny_tutorial/02_working_directory

# Please note the dot at the end of the line
cp ../00_src_files/PlasmoDB-72_PknowlesiH.gff ../00_src_files/PlasmoDB-72_PknowlesiA1H1.gff .

awk 'BEGIN{FS="\t"}{if($3=="protein_coding_gene"){print $0}}' PlasmoDB-72_PknowlesiH.gff |\
  perl -pe 's/\;.*//;s/ID=//' |\
  awk 'BEGIN{FS="\t"}{if($7=="+"){print $1 FS $9 FS $4 FS $5}else{print $1 FS $9 FS $5 FS $4}}' > p_knowlesi.gff

awk 'BEGIN{FS="\t"}{if($3=="protein_coding_gene"){print $0}}' PlasmoDB-72_PknowlesiA1H1.gff |\
  perl -pe 's/\;.*//;s/ID=//' |\
  awk 'BEGIN{FS="\t"}{if($7=="+"){print $1 FS $9 FS $4 FS $5}else{print $1 FS $9 FS $5 FS $4}}' >> p_knowlesi.gff

rm PlasmoDB-72_PknowlesiH.gff PlasmoDB-72_PknowlesiA1H1.gff
```

> Please note that the annotation files are in the general feature format ([gff](https://github.com/the-sequence-ontology/specifications/blob/master/gff3.md)), which contains nine columns.
>
> The commands above produce a tsv file with the .gff extension but the file itself is NOT in the gff format. This is just a legacy bug in MCScanX, and fixing it is out of our scope.
> 
> The commands above perform the following actions:
> - Keep records in which the third field `$3` of the gff file is a "protein_coding_gene"
> - Remove everything after the "`;`" and remove the string "`ID=`"
> - - If the gene is located in the "`+`" strand, print the coordinates in ascending order
> - - If the gene is located in the "`-`" strand, print the coordinates in descending order

We then need to obtain the main isoforms from the proteome file. This can be achieved in several ways, the following commands while not being the most efficient, is the most robust as it does not have any external dependencies. We are essentially relying on the accession numbers having an indication of the type of isoform. The script `fasta2tsv.sh` basically puts the fasta header and the corresponding sequence in a single line separated by a `tab`, we then can fetch the lines containing the main isoform by calling grep and the descriptor of the main isoform (see notes below).
```bash
cd ${HOME}/comparative_genomics/synteny_tutorial/01_cleaning

# Please note the dot at the end of the line
cp ../00_src_files/PlasmoDB-72_PknowlesiA1H1_AnnotatedProteins.fasta ../00_src_files/PlasmoDB-72_PknowlesiH_AnnotatedProteins.fasta .

fasta2tsv.sh PlasmoDB-72_PknowlesiA1H1_AnnotatedProteins.fasta | grep -w "1-p1" | sort -V | uniq | perl -pe 's/\.1-p1.*\t/\n/' > Plasmodium_knowlesi_A1H1.faa

fasta2tsv.sh PlasmoDB-72_PknowlesiH_AnnotatedProteins.fasta | grep -w "1-p1" | sort -V | uniq | perl -pe 's/\.1-p1.*\t/\n/' > Plasmodium_knowlesi_H.faa

cp Plasmodium_knowlesi_A1H1.faa Plasmodium_knowlesi_H.faa ../02_working_directory

rm PlasmoDB-72_PknowlesiH_AnnotatedProteins.fasta PlasmoDB-72_PknowlesiA1H1_AnnotatedProteins.fasta
```
> Please note that the `perl` command at the end of the line removes the number associated with the main isoform, it also removes every character after the accession number while keeping the sequence intact. The idea is to have the same identifiers in the fasta file as they appear in the gff file shown above, i.e. just keeping the gene name.
>
> A good practice is to check that there are no duplicates in the final file, and that the accession numbers are identical in both files
```bash
cd ${HOME}/comparative_genomics/synteny_tutorial/02_working_directory
grep -c ">" Plasmodium_knowlesi_A1H1.faa
grep ">" Plasmodium_knowlesi_A1H1.faa | sort -V | uniq | wc -l
grep ">" Plasmodium_knowlesi_A1H1.faa | cut -d">" -f2 | sort -V | uniq | grep -wcFf <(cut -f2 p_knowlesi.gff)
grep -wcFf <(grep ">" Plasmodium_knowlesi_A1H1.faa | cut -d">" -f2 | sort -V | uniq) p_knowlesi.gff
```
> The commands above perform the following actions
> - Count the number of sequences in the cleaned file
> - Count the number of sequences after removing potential duplicates
> - Count the number of matching sequences in the fasta file from the gff file
> - Count the number of matching sequences in the gff file from the fasta file
> 
> Ideally all four numbers should be the same, if they are not, manual inspection might be needed to find the source of the discrepancy.
>
> Try to adapt the commands above for exploring the numbers associated with *Plasmodium knowlesi* H

Once we have the files with the main isoforms we can build BLAST databases, remember we are still in `02_working_directory`.

```bash
makeblastdb -in Plasmodium_knowlesi_A1H1.faa -dbtype prot

makeblastdb -in Plasmodium_knowlesi_H.faa    -dbtype prot
```

### BLAST searches

4. Conduct the BLAST searches required by MCScanX
```bash
blastp -query Plasmodium_knowlesi_A1H1.faa -db Plasmodium_knowlesi_H.faa -num_alignments 5 -outfmt 6 -evalue 1e-12 -out Pk_A1H1_H.tsv -num_threads 8

blastp -query Plasmodium_knowlesi_H.faa    -db Plasmodium_knowlesi_A1H1.faa -num_alignments 5 -outfmt 6 -evalue 1e-12 -out Pk_H_A1H1.tsv -num_threads 8
```

> Although we are using a relatively strict e-value cutoff, it is still important to only include reciprocal BLAST hits, that's why we are conducting bidirectional searches (i.e. first using strain H as query against A1H1, then using A1H1 as query against H).

5. Keep only reciprocal blast hits to minimise the sources of noise in the analysis.
```bash
blast_datablock=$(cat Pk_A1H1_H.tsv Pk_H_A1H1.tsv | sort -V | uniq )

unique_pairs=$(echo "${blast_datablock}" | cut -f1,2 | sort -V | uniq)

possible_pairs=$(echo "${unique_pairs}" | awk 'BEGIN{FS="\t";OFS="\t";sep="\n"}{print $1,$2 sep $2,$1}' | sort -V | uniq)

non_reciprocal=$(echo "${possible_pairs}" | grep -wvFf <(echo "${unique_pairs}") | awk 'BEGIN{FS="\t";OFS="\t";sep="\n"}{print $1,$2 sep $2,$1}' | sort -V | uniq)

reciprocal=$(echo "${possible_pairs}" | grep -wvFf <(echo "${non_reciprocal}" ))

awk 'BEGIN {FS = "\t"}{if (NR == FNR) {valid[$1,$2]=1}else{if(($1,$2) in valid) {print $0 ; delete valid[$1, $2]}}}' \
  <(echo "${reciprocal}") \
  <(grep -wFf <(echo "${reciprocal}") <(echo "${blast_datablock}") ) > p_knowlesi.blast
```

> The commands above introduce a concept known as [command expansion](https://www.gnu.org/software/bash/manual/html_node/Command-Substitution.html), in simple terms, whenever we use "`variable_a=$(command_1 | command_2 | command_3)`", the commands inside braces will be evaluated first, and their output will be passed to the newly created variable "`${variable_a}`".
>
> The second type of command expansion uses a different syntax: "`<(command_1 | command_2 | command_3)`". Similar to the previous command expansion, the commands inside braces will be evaluated first, and their output will be placed in a nameless temporary file (typically referred to as "`fd63`").
>
> The idea behind using such expansions is to avoid the creation and eventual removal of unnecessary temporary files.
>
> The actions performed by the commands above are:
> - Combine the BLAST outputs in a single object ("`${blast_datablock}`")
> - Build a list of unique pairs present in the "`${blast_datablock}`" object
> - Build a list of all possible pairs, for instance, let's assume that "`${blast_datablock}`" has
> - - "A vs B"
> - - "C vs D"
> - - "D vs C"
> - - but not "B vs A"
> - "`${unique_pairs}`" will have only the first three pairs and "`${possible_pairs}`" will have:
> - - "A vs B"
> - - "B vs A"
> - - "C vs D"
> - - "D vs C"
> - Build a list of non-reciprocal pairs, in the toy example here, this list will contain "B vs A"
> - Build a list that contains only reciprocal pairs, in the toy example here, this list will contain:
> - - "C vs D"
> - - "D vs C"
> - For each of the reciprocal pairs, keep only the first line from the BLAST output
> - Save the output to a tsv file ("`p_knowlesi.blast`")

### Synteny analysis

Once we have the required files (p_knowlesi.gff and p_knowlesi.blast), we can run MCScanX, the default parameters are adequate for any genome, however, the user is encouraged to read the available options to tune MCScanX to their needs.

MCScanX might produce a singificant amount of output (html files showing the collinear blocks), to avoid overflowing the working directory with unnecessary files, we should create a specific directory for each comparison we conduct, in this case, *P. knowlesi* A1H1 vs *P. knowlesi* H.
```bash
cd ${HOME}/comparative_genomics/synteny_tutorial/02_working_directory

mkdir p_knowlesi
mv p_knowlesi.gff p_knowlesi.blast p_knowlesi
```

We can then call MCScanX and we only need to provide the prefix of the files
```bash
MCScanX -a p_knowlesi/p_knowlesi
```

### Output

The code shown above should produce a tsv file "`p_knowlesi.collinearity`" within the `p_knowlesi` directory. Here's a sample of the contents of such file

```
############### Parameters ###############
# MATCH_SCORE: 50
# MATCH_SIZE: 5
# GAP_PENALTY: -1
# OVERLAP_WINDOW: 5
# E_VALUE: 1e-05
# MAX GAPS: 25
############### Statistics ###############
# Number of collinear genes: 9670, Percentage: 94.08
# Number of all genes: 10278
##########################################
## Alignment 0: score=8034.0 e_value=0 N=161 LT727648&PKNH_01_v2 plus
  0-  0:        PKA1H_010005000 PKNH_0100200          0
  0-  1:        PKA1H_010005100 PKNH_0100300          0
  0-  2:        PKA1H_010005200 PKNH_0100400     2e-168
  0-  3:        PKA1H_010005300 PKNH_0100500          0
  0-  4:        PKA1H_010005400 PKNH_0100600      2e-84
```

- Lines starting with the "`#`" symbol are plain text and they contain a summary of the collinear blocks found between the compared species.
- Lines without the "`#`" symbol are tab separated and contain four fields
1. Alignment ID (0-) and alignment position (0:, 1:, 2:, etc)
2. Genes from Species A in the current alignment
3. Genes from Species B in the current alignment
4. e-value from the blast searches

From the output above, we can quickly check for potential duplicates.

```bash
grep -v "#" p_knowlesi/p_knowlesi.collinearity | cut -f2 | sort -V | uniq -c | sort -n | tail -n3
```

```
      1 PKA1H_140079200
      1 PKA1H_140079300
      1 PKA1H_140079500
```

```bash
grep -v "#" p_knowlesi/p_knowlesi.collinearity | cut -f3 | sort -V | uniq -c | sort -n | tail -n3
```

```
      1 PKNH_API04400
      1 PKNH_API04500
      1 PKNH_API05000
```
> `grep -v` to remove lines with "#"
> 
> `cut -f2` or `cut -f3` to select only genes from species A or species B, respectively
>
> `sort -V | uniq -c ` to count occurences of individual genes
>
> `sort -n | tail -n3` to sort the list by the genes with the highest count of occurences, if the last number is 1, it means there are no duplicates in the output

With this in mind, now we can get the one-to-one orthologues simply by running the following command:
```bash
grep -v "#" p_knowlesi/p_knowlesi.collinearity | cut -f2,3 | sort -V | uniq > p_knowlesi/p_knowlesi.pairs.tsv
```
The output will contain a pair of genes per line, each gene being present in the same collinear block shared by the two genomes.

### Caveats and limitations
- The user needs to be aware of how the genome annotations were made, as an example, annotations from funnanotate append the suffixes -T1, -T2, -T3, etc, thus, in the proteome filtering step, the user needs to adjust the grep command to properly remove secondary isoforms. Other softwares use -RA, -RB, -RC, or .1, .2, .3, etc, to name the isoforms from the genome.
- The user needs to be aware of the genome accession numbers: MCScanX reads the .gff file and takes the first column as the reference for how the genomes are organised, thus, if there are clashes in the naming of the genomes, MCScanX will produce incorrect outputs because two genes from different organisms might be placed in the "same chromosome", and will be missing from the final output. It is advisable that the user checks for duplicates in the accession numbers, both in the proteome and genome files.
- It is advisable to check for potential mix-ups in the MCScanX output, that is, it is possible that the output is correct, but the columns might be mixed in some rows:

|Species A|Species B|
|---------|---------|
|Gene_A1  |Gene_B1  |
|Gene_A2  |Gene_B2  |
|Gene_B3  |Gene_A3  |

While the pairs are correct, the order for the third pair is not, the user can check for a common prefix in the accession numbers from either species A or B and see if all accession numbers in the corresponding column match the indicated species.

### Challenge!
Now you can apply the same principle to the genomes of *Toxoplasma gondii* strains RH88 and ME49. See the [data cleaning]("data_cleaning.md") appendix for more information on challenging genomes like the one of *Toxoplasma gondii* ME49.

## Orthology-based
In the absence of a reference genome, or if the species to be compared are vastly different and conservation at the genome organisation level is not expected, the user can then proceed to take the orthology-based approach.

This protocol is significantly more complex, however, it enables more species to be compared, which is one of the limitations of the synteny-based approach.

### Data preparation
Proteomes should be prepared in the same way as in the synteny-based approach, that is, keeping only the main isoform per gene. Please refer to the [data cleaning](data_cleaning.md) section for a thorough explanation on data preparation for this tutorial

> The one-gene-one-protein can be a massive problem if the user has only transcriptome data available, typically, transcriptomes produce highly redundant datasets which are not easily parseable.
> 
> One alternative if the transcriptome was assembled using [Trinity](https://github.com/trinityrnaseq/trinityrnaseq) is to only use the super transcripts instead of the full transcriptome fasta file.
>
> Another useful approach is to run cd-hit on the amino-acid sequences derived from the super transcripts, that way the redundancy of the dataset is singnificantly reduced.

Once the fasta files contain only main isoforms we can proceed to run the orthology analysis.

Since this is a fairly more complex process, it makes sense to have a properly prepared workspace. We already set-up the directory layout in the previous section, and for this part of the tutorial we will assume the amino-acid sequences have been processed accordingly to remove secondary isoforms. Such sequences shall be placed in the "`seqs`" directory inside the "`02_working_directory`" folder inside "`${HOME}/comparative_genomics/orthology_tutorial`" 

### Data pre-processing
An orthology analysis relies heavily on the sequence similarity observed among the sequences of the compared species, thus, the quality of the sequences and their inherent complexity can greatly influence the outcome of the analysis. In the Waller lab we designed a program to increase the signal-to-noise ratio in sequence comparisons. This step is optional, but highly recommended as it produces orthogroups of increased precision, however at the expense of slightly less sensitivity. See [OrthoPrep](https://github.com/vflorelo/OrthoPrep) for more information.

OrthoPrep performs the following steps:
1. Detect low-complexity and repetitive regions in all sequences
2. Mask such regions before conducting diamond-blast comparisons
3. Calculate the effective length per protein
4. Filter the BLAST results based on the assumption that proteins from closely related organisms should retain a similar effective length
   1. The user can fine-tune the tolerance of the comparisons (see below)

The BLAST filtering step can be fine-tuned by producing a control file indicating how tolerant OrthoPrep should be, higher numbers mean higher tolerance. The options are self explanatory, two organisms from the same species should have less tolerance than two organisms from different genera. All comparisons are specified in the `control_file.tsv` which can be generated by running the following:
```bash
cd ${HOME}/comparative_genomics/orthology_tutorial/02_working_directory

make_control_file.sh \
  --fasta_dir seqs \
  --same_species 0.35 \
  --same_genus 0.40 \
  --diff_genus 0.45 \
  --decrement 0.05 > control_file.tsv

head control_file.tsv
```

```
Perkinsus_chesapeaki_ATCC50807.faa  Perkinsus_chesapeaki_ATCC50807.faa	0.35	0.3
Perkinsus_chesapeaki_ATCC50807.faa	Plasmodium_berghei_ANKA.faa	0.45	0.4
Perkinsus_chesapeaki_ATCC50807.faa	Plasmodium_falciparum_3D7.faa	0.45	0.4
Perkinsus_chesapeaki_ATCC50807.faa	Plasmodium_knowlesi_A1H1.faa	0.45	0.4
Perkinsus_chesapeaki_ATCC50807.faa	Plasmodium_knowlesi_H.faa	0.45	0.4
Perkinsus_chesapeaki_ATCC50807.faa	Plasmodium_reichenowi_CDC.faa	0.45	0.4
Perkinsus_chesapeaki_ATCC50807.faa	Toxoplasma_gondii_ME49.faa	0.45	0.4
Perkinsus_chesapeaki_ATCC50807.faa	Toxoplasma_gondii_RH88.faa	0.45	0.4
Plasmodium_berghei_ANKA.faa	Plasmodium_berghei_ANKA.faa	0.35	0.3
Plasmodium_berghei_ANKA.faa	Plasmodium_falciparum_3D7.faa	0.40	0.35
```

Once we have specified the filtering parameters for OrthoPrep we can submit the script [`orthoprep.sbatch`](orthoprep.sbatch) to the SLURM queuing system. The users are encouraged to adjust the script to their needs, i.e. number of cores, run-time, etc.
```bash
cat orthoprep.sbatch
```
```
#!/bin/bash
#SBATCH --job-name orthoprep
#SBATCH --output   orthoprep.%j.log
#SBATCH --error    orthoprep.%j.err
#SBATCH --ntasks   16
#SBATCH --mem      32gb
#SBATCH --time     96:00:00
module load OrthoPrep/0.0.1
OrthoPrep.sh \
  --fasta_dir seqs \
  --search_method diamond_vlow \
  --blast_filter TRUE \
  --eff_len TRUE \
  --masking TRUE \
  --threads 16 \
  --control_file control_file.tsv
```
To submit the script to the queue, we simply run the following command
```bash
sbatch orthoprep.sbatch
```

> Please note that the search method option must be available in the orthofinder settings, do consult with your admin what are the available options and how to modify them.
>
> All parameters can be set to FALSE, however, we recommend leaving them as they are as they do improve the results of the orthology analysis.

OrthoPrep produces a directory with the name "`OrthoPrep-2026-12-19`" (or whatever is the current date), that can be directly passed to OrthoFinder. In the background, OrthoPrep simply created a file structure identical to the expected input of OrthoFinder, however, the BLAST results are filtered, in case the user wants to roll back to unfiltered results, they have two options, to restore a backup from within the OrthoPrep directory, or to call OrthoFinder on the unfiltered sequences living in the `seqs` directory.

The next step is to run OrthoFinder on the OrthoPrep output diretory.
The provided script [orthofinder.sbatch](orthofinder.sbatch) will not produce fully resolved orthologues as this is a time-consuming step and ultimately, not strictly necessary for any downstream analysis. The following code will stop after placing the amino-acid sequences in orthogroups (gene-families). It will also produce a file containing the counts per species per gene-family so that analysis on gene-family evolution can be readily performed. In a nutshell, OrthoFinder will take the all-vs-all searches that were conducted in the OrthoPrep step and will use Markov clustering to resolve relationships among protein sequences based on their sequence similarity.

```bash
cat orthofinder.sbatch
```
```
#!/bin/bash
#SBATCH --job-name orthofinder
#SBATCH --output   orthofinder.%j.log
#SBATCH --error    orthofinder.%j.err
#SBATCH --ntasks   16
#SBATCH --mem      32gb
#SBATCH --time     96:00:00
module load OrthoFinder/2.5.5
orthofinder.py \
  -t 16 \
  -a 16 \
  -M msa \
  -S diamond_vlow \
  -A mafft \
  -T iqtree \
  --fewer-files \
  -og \
  -I 1.5 \
  -b OrthoPrep-2026-12-19
```
To submit the script to the queue, we simply run the following command
```bash
sbatch orthofinder.sbatch
```
Once the run finishes, there will be a directory named `OrthoFinder/Results_Dec20/` (or whatever the current date is) inside the `OrthoPrep-2026-12-19` directory, to avoid clashes and unnecessarily complicated file layouts, we strongly recommend moving the `OrthoFinder/Results_Dec20/` directory to the working place
```bash
mv OrthoPrep-2026-12-19/OrthoFinder/Results_Dec20/ ./OrthoFinder-2026-12-20
```

From here on, the user can directly interpret the produced tables (under the "`OrthoFinder-2026-12-20/Orthogroups`" directory):
- Orthogroups.tsv
- Orthogroups_UnassignedGenes.tsv
- Orthogroups.GeneCount.tsv

The first file contains a table with all the shared proteins among species, one species per column, one orthogroup (gene-family) per row.

The second file contains a table with the proteins that are exclusive to each species, one species per column, one protein per row.

The third file contains the number of proteins/genes per orthogroup (gene-family), one species per column. This file can be used with programs like [CAFE5](https://github.com/hahnlab/CAFE5) to do quantitative analysis on the evolution of gene families.

## Downstream analyses
In full transparency, we are not after fully resolved orthologues given that the run-time for the full pipeline scales up exponentially with the number of species and the number of sequences per species and the presence of orthogroups containing gene families with massive expansions. If the user wants to run the full pipeline, they simply need to remove the option `-og` from the script above.

For the last part of the protocol we will use a collection of scripts developed in our group, all of them available in the [OrthoCode](https://github.com/vflorelo/OrthoCode) github repository
```bash
cd ${HOME}/comparative_genomics/orthology_tutorial/02_working_directory

mkdir OrthoCode-2026-12-21

cp OrthoFinder-2026-12-20/Orthogroups/*.tsv OrthoCode-2026-12-21

cd OrthoCode-2026-12-21

dos2unix Orthogroups.tsv Orthogroups_UnassignedGenes.tsv Orthogroups.GeneCount.tsv

perl -pi -e 's/ //g' Orthogroups.tsv Orthogroups_UnassignedGenes.tsv Orthogroups.GeneCount.tsv
```

OrthoCode essentially transforms an Orthology table into a presence/absence matrix that can be indexed and then compared to a species tree to try to determine the phylogenetic origin of specific proteins. It can also be used to query a tree specifying different rooting points to see if a protein has an unconventional distribution (lateral gene transfer).

OrthoCode is heavily tailored for the output of OrthoFinder, and there are no immediate plans to change this in the near future.

The following code processes the OrthoFinder output to make it more manageable in downstream analysis

We first produce a table containing all proteins, shared and exclusive.
```bash
cat Orthogroups.tsv <(tail -n+2 Orthogroups_UnassignedGenes.tsv) > Orthogroups.Full.tsv
```

Then we need to calculate the number of proteins per orthogroup (regardless of it being shared or exclusive).
```bash
get_full_counts.py
```

 will need an ancilliary file "`species_list`" for the remaining steps, this file contains the list of species in the analysis, which can be easily produced by running the following
```bash
get_tsv_headers.sh Orthogroups.tsv | tail -n+2 | cut -d\: -f2 > species_list
```

Once we have the `species_list` file, we can encode the orthogroups as strings containing only 0s or 1s to indicate presence or absence of representatives per orthogroup in each species.

```bash
get_og_matrices.py
```

The resulting file has the following information
```
Orthogroup	Matrix
OG0000000	00100100
OG0000001	00100000
OG0000002	00000100
OG0000003	01000000
OG0000004	00000100
OG0000005	10000000
OG0000006	10000000
OG0000007	00011000
OG0000008	10000000
```

With the second column being a textual representation of the distribution of proteins in that orthogroup across the species included in the `species_list` file. As an example, OG0000000 is present in P. falciparum (third species in the list) and P. reichenowi (sixth species in the list) but absent in the rest of species. Conversely, OG0000005 is present only in P. chesapeaki (first species in the list), but absent in the rest of species.

> Important note, if the species_list file is modified, `get_og_matrices.py` should be run again with the updated list.

Once we have the distribution of species per orthogroup, now we can determine what is the potential origin of each orthogroup. For such a purpose we need an evolutionary framework in the shape of a species tree.

The most important part of the OrthoCode pipeline relies on said species tree, this tree can be produced manually in the Newick format, or can be inferred from multiple sequence alignments of single copy orthologues. Whatever the case, the species present in the tree need to be the same as the ones present in the Orthogroups table as well as in the species list file.

For the toy example shown above (eight species), the species tree should look like this
```
             +-Plasmodium_falciparum_3D7
      +------+
      |      +-Plasmodium_reichenowi_CDC
      |
    +-+      +-Plasmodium_knowlesi_A1H1
    |  |  +--+
    |  |  |  +-Plasmodium_knowlesi_H
    |  +--+
 +--+     +---Plasmodium_berghei_ANKA
 |  |
 |  |       +-Toxoplasma_gondii_ME49
 |  +-------+
-+          +-Toxoplasma_gondii_RH88
 |
 +------------Perkinsus_chesapeaki_ATCC50807
```
However, we need the tree in the Newick format, which is a plain text file that should look like this:
```
((((Plasmodium falciparum 3D7,Plasmodium reichenowi CDC),((Plasmodium knowlesi A1H1,Plasmodium knowlesi H),Plasmodium berghei ANKA)),(Toxoplasma gondii ME49,Toxoplasma gondii RH88)),Perkinsus chesapeaki ATCC 50807);
```

With the species tree in place (filename set to "`species_tree.nwk`") then we can run OrthoCode to assign an origin to each orthogroup based on its distribution (taken from the `Orthogroups.presence.tsv` file) across different species (taken from the `species_list` file) according to the evolutionary history of the analysed species (taken from the `species_tree.nwk` file).
```bash
get_og_nodes.py
```

Under the hood, `get_og_nodes.py` traverses the tree assigning a number to each node (square brackets), so that our tree now looks like this. For reference the program generates an image in the svg format with the node numbers assigned on the tree.

```
                              +--Plasmodium_falciparum_3D7     [10]
                 +----[8]-----+
                 |            +--Plasmodium_reichenowi_CDC     [11]
                 |
           +-[5]-+            +--Plasmodium_knowlesi_A1H1      [14]
           |     |     +-[13]-+
           |     |     |      +--Plasmodium_knowlesi_H         [15]
           |     +-[9]-+
     +-[3]-+           +---------Plasmodium_berghei_ANKA       [12]
     |     |
     |     |                  +--Toxoplasma_gondii_ME49         [6]
     |     +--------[4]-------+
-[1]-+                        +--Toxoplasma_gondii_RH88         [7]
     |
     +---------------------------Perkinsus_chesapeaki_ATCC50807 [2]
```

At each node the program finds the descendant species, and from the presence/absence matrix, it fetches the orthogroups that are present in such species (with some tolerance for absences).

The second output of get_og_nodes.py is a table containing the orthogroups and the most likely ancestral node.

```
Orthogroup	anc_node
OG0000000	8
OG0000001	10
OG0000002	11
OG0000003	12
OG0000004	11
OG0000005	2
OG0000006	2
OG0000007	13
OG0000008	2
```

Using the same examples as in the `get_og_matrices.py`, we can see that OG0000000 most likely originated in the ancestor of P. falciparum and P. reichenowi. Conversely, OG0000005 is exclusive to P. chesapeaki, thus, it is assigned the ancestral node 2. 

Once the orthogroups have been assigned to a specific origin (node), we can get the individual protein origins by running the following commands:
```bash
for species in $(cat species_list)
do
  get_species_nodes.py ${species}
done
```

The output will be a tsv file per species indicating the ancestral node of each gene
```bash
head Plasmodium_falciparum_3D7.Nodes.tsv
```
```
accession Orthogroup	anc_node
PF3D7_0901100	OG0000000	8
PF3D7_0100200	OG0000001	10
PF3D7_0100400	OG0000001	10
PF3D7_0100800	OG0000001	10
PF3D7_0100900	OG0000001	10
PF3D7_0101000	OG0000001	10
PF3D7_0101600	OG0000001	10
PF3D7_0115200	OG0000001	10
PF3D7_0115600	OG0000001	10
```

Finally, the user might be interested in having a table with one-to-one pairs of orthologues. Intuitively, the user might just select the columns corresponding to the species of interest, however, this brings the problem of orthogroups containing many-to-many orthologues.

To partially solve this problem we provided as part of OrthoCode a script to process the orthogroups table to produce a more-simple, albeit longer, table. In the following toy example we have a single orthogroup with two genes from species A and three genes from species B.

|Orthogroup|Species A|Species B|
|----------|---------|---------|
|OG0001|Gene_A1,Gene_A2|Gene_B1,Gene_B2,Gene_B3|

After unfolding the orthogroup, the resulting table looks like this

|Species A|Species B|
|---------|---------|
|Gene_A1  |Gene_B1  |
|Gene_A1  |Gene_B2  |
|Gene_A1  |Gene_B3  |
|Gene_A2  |Gene_B1  |
|Gene_A2  |Gene_B2  |
|Gene_A2  |Gene_B3  |

To produce the table, we simply need to run `get_one_to_one.py` on the table `Orthogroups.tsv` indicating the species we want in the output

```bash
get_one_to_one.py \
  --tsv_file Orthogroups.tsv \
  --species_a Plasmodium_falciparum_3D7 \
  --species_b Plasmodium_reichenowi_CDC \
  --out_file Pfal_Prei.tsv

head Pfal_Prei.tsv
```
```
Plasmodium_falciparum_3D7       Plasmodium_reichenowi_CDC
PF3D7_0901100   PRCDC_0002300
PF3D7_0901100   PRCDC_0002400
PF3D7_0901100   PRCDC_0002500
PF3D7_0901100   PRCDC_0002800
PF3D7_0901100   PRCDC_0003000
PF3D7_0901100   PRCDC_0003200
PF3D7_0901100   PRCDC_0004400
PF3D7_0901100   PRCDC_0006200
PF3D7_0901100   PRCDC_0007400
```
> Please note that the species names should be identical to the ones present in the table, in the `species_list` file and in the `species_tree.nwk` file.