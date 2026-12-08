#!/bin/bash

awk -F '\t' '$3 == "gene" && $7 == "-" && $9 ~ /(^|;)gene_name=[^AZH;][^;]{3,}(;|$)/' "$1"
