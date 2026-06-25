# circledna-annovar：在 V1 基础上增补 eccDNA Quarto 报告所需 R 包
# Galaxy 工具 eccdna_annovar / eccdna_qc_filter / eccdna_recurrent / eccdna_group_gene_diff
#
# R 包需求（按 qmd library()）：
#   全部工具：knitr, readr
#   eccdna_qc_filter / eccdna_group_gene_diff / eccdna_recurrent（Quarto 图）：ggplot2, scales
#   ggrepel（可选）：组间差异图基因标签，未安装时自动跳过
#   eccdna_lib：仅 Python，无 R 依赖
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/circledna-annovar
#   docker build -t quay.io/1733295510/circledna-annovar:V1.1 .
#   docker tag quay.io/1733295510/circledna-annovar:V1.1 \
#     genaibase-cn-beijing.cr.volces.com/genaibase/circledna-annovar:v1
#   docker push genaibase-cn-beijing.cr.volces.com/genaibase/circledna-annovar:v1

FROM quay.io/1733295510/circledna-annovar:V1

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="circledna-annovar"
LABEL org.opencontainers.image.description="circledna-annovar V1 + ggplot2/scales for eccDNA QC Quarto plots."

ENV DEBIAN_FRONTEND=noninteractive

USER root
WORKDIR /work

RUN set -eux; \
    R -e "cran <- 'https://cloud.r-project.org'; \
    required <- c('knitr', 'readr', 'ggplot2', 'scales'); \
    missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]; \
    if (length(missing)) install.packages(missing, repos = cran, ask = FALSE); \
    invisible(sapply(required, function(pkg) { \
      if (!require(pkg, character.only = TRUE, quietly = TRUE)) { \
        stop('Failed to load package: ', pkg) \
      } \
    })); \
    cat('circledna-annovar R packages OK\n')"

RUN set -eux; \
    command -v table_annovar.pl; \
    command -v annotate_variation.pl; \
    python3 --version; \
    quarto --version | head -1; \
    Rscript -e "library(knitr); library(readr); library(ggplot2); library(scales); cat('circledna-annovar runtime OK\n')"
