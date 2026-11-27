# Base image https://hub.docker.com/u/rocker/
ARG R_VERSION=4.5
FROM rocker/shiny:${R_VERSION}

ARG EVA_REPO=https://github.com/abtassociates/eva.git
ARG EVA_BRANCH=main
ARG EVA_REF=main

# install debian packages needed for R compilation and git
RUN apt-get update -qq && \
    apt-get -y --no-install-recommends install --only-upgrade linux-libc-dev && \
    apt-get -y --no-install-recommends install \
    cmake \
    curl \
    xz-utils \
    libssl-dev \
    libxml2-dev \
    libnode-dev \
    libicu-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    libwebp-dev \
    git && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*


# clone eva
RUN git clone --branch "${EVA_BRANCH}" --single-branch "${EVA_REPO}" /app && \
    git -C /app checkout "${EVA_REF}"

WORKDIR /app

# .Rprofile bootstraps the renv version pinned by eva/renv/activate.R
RUN Rscript -e 'renv::restore()'

# create metadata directory and set permissions
RUN mkdir -p /srv/shiny-efs/eva/metadata-analysis/metadata && \
    chown -R shiny:shiny /srv/shiny-efs

# expose port
EXPOSE 3838

# run app on container start
CMD ["R", "-e", "shiny::runApp('/app', host = '0.0.0.0', port = 3838)"]
