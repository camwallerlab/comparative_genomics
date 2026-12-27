# Data cleaning
Before conducting any type of analysis the user needs to be familiarised with the concepts of protein-level, transcript-level and gene-level.

Let's suppose a hypothetical gene, PF3D7_0100100, consisting of five exons, of which exons 3, 4 and five are protein coding, while exons 1 and 2 are regulatory. In this toy example, the organism produces two distinct isoforms, T1 containing exons 1, 3, 4 and 5, and T2 containing exons 2, 3, 4 and 5. While the transcript isoforms are different from one another, the protein sequences produced by T1 and T2 are identical.

![Levels](images/levels.png)

The toy example above, however simple, has significant consequences in the way we obtain and interpret the results from different technologies. The user can readily distinguish (and quantify) isoforms T1 and T2 by means of RNA-Seq, however, it is impossible to distinguish proteins from T1 and T2 using mass spectrometry, essentially because they are the same protein, except they have different accession numbers.

From a functional point of view it makes sense to perform analysis at the protein or transcript level, however, for the purposes of comparative genomics we need to keep the data only at the gene level. One of the main reasons for conducting gene-level analyses is to prevent artifical inflation of metrics associated with the isoforms.

Let's suppose two organisms having a single copy of a gene each, however, organism "A" produces 3 isoforms and organism "B" produces a single isoform. If we conduct an orthology analysis at the transcript or protein levels, we would be wrongly concluding that organism "A" had a gene-family expansion. If on the other hand, we conduct a synteny-based analysis at the transcript or protein levels, we would wrongly conclude that organism "A" had two tandem duplications.

To solve that problem, it is strongly recommended to remove isoforms from the data before conducting any analysis. This can be time consuming since the annotations are not always intuitively indicative of what is a main or a secondary isoform.

# Examples of naming conventions
Not two genome projects are the same, the research groups can use different genome-annotation software, different experimental sources of evidence for gene-prediction, and the inherent differences among organisms.

> Users are advised to explore their data thoroughly before conducting any type of analysis. There is an unwritten rule in data science stating that most of the time invested in analysing data is data cleaning and preparation.

We picked eight organisms with different naming conventions so that users can familiarise themselves with multiple strategies for data cleaning.

## Intuitive or obvious naming conventions
Depending on their curation level, public databases may have adequate and user-friendly naming conventions, a good example of such databases is PlasmoDB in particular with the genomes of reference strains.

```bash
grep -m5 \> PlasmoDB-72_Pfalciparum3D7_AnnotatedProteins.fasta | cut -d' ' -f1
```
```
>PF3D7_0100100.1-p1
>PF3D7_0100200.1-p1
>PF3D7_0100300.1-p1
>PF3D7_0100400.1-p1
>PF3D7_0100600.1-p1
```

The suffix "`.1-p1`" is a clear indication of the different isoforms present in a proteome/transcriptome, an easy way to find out about secondary isoforms is to run the following code:

```bash
grep \> PlasmoDB-72_Pfalciparum3D7_AnnotatedProteins.fasta |\
  cut -d" " -f1 |\
  cut -d"." -f2 |\
  sort -V |\
  uniq -c |\
  sort -n
```
```
      4 3-p1
     67 2-p1
   5318 1-p1
```

To verify that this is actually the case, we can run the complementary code shown here, and only four genes should have three different isoforms
```bash
grep \> PlasmoDB-72_Pfalciparum3D7_AnnotatedProteins.fasta |\
  cut -d" " -f1 |\
  cut -d"." -f1 |\
  sort -V |\
  uniq -c |\
  sort -n |\
  awk '{if($1==3){print $2}}'
```
```
>PF3D7_0613000
>PF3D7_0905700
>PF3D7_1015200
>PF3D7_1404600
```

The process for cleaning this type of data is straightforward:

1. Fetch the accession numbers that contain "`1-p1`"
2. Remove any additional information from the fasta headers
```bash
fasta2tsv.sh PlasmoDB-72_Pfalciparum3D7_AnnotatedProteins.fasta |\
  grep -w "1-p1" |\
  sort -V |\
  uniq |\
  perl -pe 's/\.1-p1.*\t/\n/' > Plasmodium_falciparum_3D7.faa
```

> The same principle applies to all the Plasmodium proteomes covered in this tutorial
>
> **It should not be assumed that all sequences coming from the same repository have the same naming convention**
>
> **Accession numbers should always be examined after cleaning, specially to track duplicates**

## Intuitive but NOT obvious naming conventions
Similar to the genomes/proteomes fetched from PlasmoDB, *some* proteomes from ToxoDB have an intuitive naming convention although it is not immediately obvious what are the main isoforms

```bash
grep -m10 \> ToxoDB-72_TgondiiRH88_AnnotatedProteins.fasta | cut -d"|" -f1,2
```
```
>KAF4646047.1 | transcript=TGRH88_018340_t1 
>KAF4646048.1 | transcript=TGRH88_018350_t1 
>KAF4646049.1 | transcript=TGRH88_018360_t1 
>KAF4646050.1 | transcript=TGRH88_018370_t1 
>KAF4646051.1 | transcript=TGRH88_018380_t1 
>KAF4646052.1 | transcript=TGRH88_018390_t1 
>KAF4646053.1 | transcript=TGRH88_018400_t1 
>KAF4646054.1 | transcript=TGRH88_018410_t1 
>KAF4646055.1 | transcript=TGRH88_018420_t1 
>KAF4646056.1 | transcript=TGRH88_018430_t1
```

> In this example, the first part of the fasta header is the accession number which is shared with GenBank and other public databases like ENA and DDBJ.
>
> As a consequence, it should be noted that the number after the dot in that accession number does **NOT** correspond to whether the protein comes from a main isoform or not, instead, the number after the dot indicates the number of revisions that each sequence has. Therefore, we will not filter based on that part of the accession number
>
> However, the actual clue about the isoforms present in the proteome comes from the second part of the fasta header, the suffix "`_t1`", which is the pattern we will use to filter the proteome

Again, we can check if that's the case by exploring the data:

```bash
grep \> ToxoDB-72_TgondiiRH88_AnnotatedProteins.fasta | \
  cut -d"|" -f2 | \
  cut -d"=" -f2 | \
  cut -d"_" -f3 | \
  sort -V | \
  uniq -c | \
  sort -n
```

```
   8316 t1
```

Having checked that we only have main isoforms, we then rename the fasta headers so that they include the accession numbers from ToxoDB instead of the accession numbers from Genbank:

```bash
fasta2tsv.sh ToxoDB-72_TgondiiRH88_AnnotatedProteins.fasta | \
  grep "_t1" | \
  perl -pe 's/\>.*transcript=/\>/;s/_t1.*\t/\n/' > Toxoplasma_gondii_RH88.faa
```

> **It should not be assumed that all sequences coming from the same repository have the same naming convention**
>
> **Accession numbers should always be examined after cleaning, specially to track duplicates**


## Non-intuitive naming conventions
Genbak has most of its systems automated, thus, whenever a research group submits a genome, each protein will be assigned an accession number with virtually no information about the isoform from which the protein was expressed. However, the genome annotation files hosted in genbank still retain such information.

```bash
grep -m5 \> GCA_978019755.1_chesapeaki_protein.faa
```
```
>CAO5976617.1 Putative reverse transcriptase domain-containing protein [Perkinsus chesapeaki]
>CAO5976620.1 Putative oxygen sensor histidine kinase response regulator devs/doss, partial [Perkinsus chesapeaki]
>CAO5976623.1 Putative chloride conductance regulatory protein [Perkinsus chesapeaki]
>CAO5976626.1 Hypothetical protein CAMPCHE_100004 [Perkinsus chesapeaki]
>CAO5976629.1 Hypothetical protein CAMPCHE_100005 [Perkinsus chesapeaki]
```

```bash
awk 'BEGIN{FS="\t"}{if($3=="mRNA"){print $9}}' GCA_978019755.1_chesapeaki_genomic.gff | \
  cut -d";" -f1,2  | \
  head
```
```
ID=rna-CAMPCHE_100001;Parent=gene-CAMPCHE_100001
ID=rna-CAMPCHE_100002;Parent=gene-CAMPCHE_100002
ID=rna-CAMPCHE_100003;Parent=gene-CAMPCHE_100003
ID=rna-CAMPCHE_100004;Parent=gene-CAMPCHE_100004
ID=rna-CAMPCHE_100005;Parent=gene-CAMPCHE_100005
ID=rna-CAMPCHE_100006;Parent=gene-CAMPCHE_100006
ID=rna-CAMPCHE_100007;Parent=gene-CAMPCHE_100007
ID=rna-CAMPCHE_100008;Parent=gene-CAMPCHE_100008
ID=rna-CAMPCHE_100009;Parent=gene-CAMPCHE_100009
ID=rna-CAMPCHE_100010;Parent=gene-CAMPCHE_100010
```

If there are genes with multiple transcripts we can easily check if that's the case, we first count the number of individual genes, and then we count the number of transcript-gene pairs, if all genes have only one isoform (the main isoform), both numbers should be the same
```bash
awk 'BEGIN{FS="\t"}{if($3=="mRNA"){print $9}}' GCA_978019755.1_chesapeaki_genomic.gff | \
  cut -d";" -f2  | \
  sort -V | \
  uniq | \
  wc -l
awk 'BEGIN{FS="\t"}{if($3=="mRNA"){print $9}}' GCA_978019755.1_chesapeaki_genomic.gff | \
  cut -d";" -f1,2  | \
  sort -V | \
  uniq | \
  wc -l
```
```
31653
31653
```

Knowing this, we can generate the proteome from the annotation file and the genome fasta file, but first we need some additional processing.
```bash
gff3sort.pl \
  --precise GCA_978019755.1_chesapeaki_genomic.gff \
  > Perkinsus_chesapeaki_ATCC50807.gff

gffread \
  -y Perkinsus_chesapeaki_ATCC50807.faa \
  -g GCA_978019755.1_chesapeaki_genomic.fna \
  Perkinsus_chesapeaki_ATCC50807.gff

grep -m5 \> Perkinsus_chesapeaki_ATCC50807.faa
```
```
FASTA index file GCA_978019755.1_chesapeaki_genomic.fna.fai created.
>rna-CAMPCHE_100001
>rna-CAMPCHE_100002
>rna-CAMPCHE_100003
>rna-CAMPCHE_100004
>rna-CAMPCHE_100005
```

The last step would be to remove the unnecessary "`rna-`" string in the cleaned proteome fasta file.

```bash
perl -pi -e 's/rna-//' Perkinsus_chesapeaki_ATCC50807.faa
```

## Nightmarish naming conventions

There are genomes/proteomes whose naming convention is rather intricate complicating the data cleaning process. In such cases the user is advised either to step away and leave the data unprocessed, or to invest some time in cleaning the data in a different way.

A rather unexpected example of this naming convention is the genome of Toxoplasma gondii ME49. Let's have a look.

```bash
grep -m10 \> ToxoDB-72_TgondiiME49_AnnotatedProteins.fasta | \
  cut -d">" -f2 | \
  cut -d" " -f1
```
```
TGME49_287280.P3173
TGME49_292920-t26_1-p1
TGME49_292935.P3268
TGME49_292950.P3269
TGME49_292960-t26_1-p1
TGME49_292975-t26_1-p1
TGME49_293000.P3270
TGME49_293010.P3271
TGME49_293040-t26_1-p1
TGME49_293050.P3272
```

Whereas the gene naming convention seems to be adequate, the suffixes are both inconsistent and not intuitive. To make things worse, around half of the genes have the suffix "`t26_#-p#`" and the other half has "`.P####`", in neither case the isoform is specified.

For the sake of completeness we created the script [`clean_tgme49.sh`](clean_tgme49.sh) to automatically select proteins encoded in genes with a single isoform, and from the genes with multiple isoforms, select the longest protein.

> It is not always true that the main isoform encodes the longest protein, so special care needs to be taken with genomes/proteomes with inconsistent naming conventions
>
> While the script mentioned above works well for the genome/proteome of T. gondii ME49, it should be adjusted for other genomes and proteomes.
