# circledna-annovar：eccDNA / microDNA ANNOVAR 区域注释运行环境
# 与 Galaxy 工具 eccdna_annovar.xml 中声明的镜像一致。
# 仅安装 ANNOVAR + Perl；工具脚本与 humandb 由 Galaxy PVC / 集群挂载在任务运行时提供。
#
# ANNOVAR 不在 bioconda（许可限制），构建上下文需包含 annovar/*.pl。
# 本地刷新脚本：./prepare_annovar.sh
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
ENV PATH="/opt/annovar:${PATH}"

USER root
WORKDIR /work

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        perl \
        libpod-perl; \
    rm -rf /var/lib/apt/lists/*

COPY annovar/ /opt/annovar/
RUN set -eux; \
    chmod +x /opt/annovar/*.pl

RUN set -eux; \
    command -v table_annovar.pl; \
    command -v annotate_variation.pl; \
    python3 --version; \
    quarto --version | head -1; \
    echo "circledna-annovar runtime OK"
