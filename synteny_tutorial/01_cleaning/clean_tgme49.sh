#!/bin/bash
fasta_file="ToxoDB-72_TgondiiME49_AnnotatedProteins.fasta"
out_file="Toxoplasma_gondii_ME49.faa"
full_list=$(grep  ">" ${fasta_file}   | cut -d" " -f1 | cut -d">" -f2 | sort -V | uniq) 
single_old=$(echo "${full_list}" | grep    t26_1-p1 | cut -d\- -f1 | sort -V | uniq -c | awk '{if($1==1){print $2}}' )
single_new=$(echo "${full_list}" | grep -v t26_1-p1 | cut -d\. -f1 | sort -V | uniq -c | awk '{if($1==1){print $2}}' )
multiple=$(echo   "${full_list}" | grep -wvFf <(echo "${single_old}") | grep -wvFf <(echo "${single_new}") | cut -d"-" -f1 | cut -d\. -f1 | sort -V | uniq )
datablock=$(fasta2tsv.sh ${fasta_file} | perl -pe 's/\>//;s/\ .*\t/\t/' | grep -wFf <(echo "${multiple}") | sort -V | uniq | awk 'BEGIN{FS="\t"}{print $1 FS length($2) FS $2}')
longest=""
for prot_id in ${multiple}
do
    cur_longest=$(echo "${datablock}" | grep "${prot_id}" | sort -nrk2 | head -n1 | cut -f1)
    longest=$(echo -e "${longest}\n${cur_longest}")
done
longest=$(echo "${longest}" | sort -V | uniq | grep -v ^$ | grep .)
out_list=$(echo -e "${single_old}\n${single_new}\n${longest}" | sort -V | uniq | grep -v ^$ | grep .)
fasta2tsv.sh ${fasta_file} | grep -wFf <(echo "${out_list}") | sort -V | uniq | perl -pe 's/ .*\t/\n/;' | perl -pe 's/\..*//;s/\-.*//' > ${out_file}
