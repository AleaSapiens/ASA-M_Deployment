FROM rocker/shiny-verse:4.4.3

RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libfontconfig1-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages(c( \
    'shiny', 'shinyWidgets', 'shinythemes', 'DT', 'jsonlite', 'httr', \
    'ggplot2', 'data.table', 'shapviz', 'kernelshap', \
    'mlr3verse', 'xgboost', 'remotes' \
    ), repos='https://cloud.r-project.org/', Ncpus = 4)"

RUN R -e "remotes::install_github('mlr-org/mlr3extralearners', upgrade = 'never')"

RUN R -e "remotes::install_url('https://github.com/catboost/catboost/releases/download/v1.2.5/catboost-R-linux-x86_64-1.2.5.tgz', INSTALL_opts = c('--no-multiarch', '--no-test-load'))"

WORKDIR /srv/shiny-server/
COPY . /srv/shiny-server/

RUN chown -R shiny:shiny /srv/shiny-server/

EXPOSE 7860

USER shiny

CMD ["R", "-e", "shiny::runApp('/srv/shiny-server', host = '0.0.0.0', port = 7860)"]