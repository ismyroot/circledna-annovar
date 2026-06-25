# circledna-annovar：在 V1 基础上增加 eccDNA Quarto 质控绘图等 R 依赖
# 与 Galaxy 工具 eccdna_* 中声明的镜像一致。
#
# 基础镜像 quay.io/1733295510/circledna-annovar:V1 已含：
#   ANNOVAR、Perl、Python3、Quarto、TeX、knitr、readr
#
# 本层增补：ggplot2、scales（eccdna_qc_filter 等质控图 PDF 输出）
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/circledna-annovar
#   docker build -t quay.io/1733295510/circledna-annovar:V1.0.1 .
#   docker tag quay.io/1733295510/circledna-annovar:V1.0.1 \
#     genaibase-cn-beijing.cr.volces.com/genaibase/circledna-annovar:v1
#   docker push genaibase-cn-beijing.cr.volces.com/genaibase/circledna-annovar:v1

FROM quay.io/1733295510/circledna-annovar:V1

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="circledna-annovar"
LABEL org.opencontainers.image.description="ANNOVAR + Quarto; V1 runtime with ggplot2/scales for eccDNA QC plots."

USER root
WORKDIR /work

RUN set -eux; \
    R -e "options(timeout = max(600, getOption('timeout'))); \
    nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
    if (is.na(nc) || nc < 1) nc <- 4L; \
    Sys.setenv(MAKEFLAGS = paste0('-j', nc)); \
    install.packages(c('ggplot2', 'scales'), \
      repos = 'https://cloud.r-project.org', ask = FALSE, Ncpus = nc)"

RUN set -eux; \
    R -e "suppressPackageStartupMessages({ \
      library(knitr); library(readr); library(ggplot2); library(scales); \
      cat('circledna-annovar OK: ggplot2 ', as.character(packageVersion('ggplot2')), \
          ' scales ', as.character(packageVersion('scales')), '\n') \
    })"; \
    command -v table_annovar.pl; \
    command -v annotate_variation.pl; \
    python3 --version; \
    quarto --version | head -1
