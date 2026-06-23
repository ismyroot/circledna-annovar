# circledna-annovar：eccDNA / microDNA ANNOVAR 区域注释运行环境
# 与 Galaxy 工具 eccdna_annovar.xml 中声明的镜像一致。
# 仅安装 ANNOVAR + Perl；工具脚本与 humandb 由 Galaxy PVC / 集群挂载在任务运行时提供。
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/circledna-annovar
#   docker build -t quay.io/1733295510/circledna-annovar:V1.0.0 .
#   docker tag quay.io/1733295510/circledna-annovar:V1.0.0 \
#     genaibase-cn-beijing.cr.volces.com/genaibase/circledna-annovar:v1
#   docker push genaibase-cn-beijing.cr.volces.com/genaibase/circledna-annovar:v1

FROM quay.io/1733295510/ampliconsuite:V3

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="circledna-annovar"
LABEL org.opencontainers.image.description="ANNOVAR (refGene + cytoBand) on ampliconsuite runtime (R/Quarto/TeX) for eccDNA microDNA region annotation."

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/opt/conda/bin:${PATH}"

USER root
WORKDIR /work

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        wget \
        ca-certificates \
        bzip2; \
    wget -q https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh; \
    bash /tmp/miniconda.sh -b -p /opt/conda; \
    rm /tmp/miniconda.sh; \
    /opt/conda/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main; \
    /opt/conda/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r; \
    /opt/conda/bin/conda install -y -n base -c bioconda -c conda-forge annovar; \
    /opt/conda/bin/conda clean -afy; \
    apt-get purge -y --auto-remove wget bzip2; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    command -v table_annovar.pl; \
    command -v annotate_variation.pl; \
    python3 --version; \
    quarto --version | head -1; \
    echo "circledna-annovar runtime OK"
