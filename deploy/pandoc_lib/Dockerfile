FROM alpine:3.24 AS builder

COPY "./scripts/pdfbuilder.sh" "/app/scripts/pdfbuilder.sh"
COPY "./typeset/" "/app/typeset/"

WORKDIR /app

RUN <<EOF

ruleset() {
if ! MODE="install-deps" PDFBUILDER_VERBOSE="1" . "./scripts/pdfbuilder.sh"
    echo "|> [ERROR:] could not run the function [install_deps]. Exiting now..."
    return 1
fi
echo "|> [PASS]: successfully ran the function [install_deps]. Proceeding..."


if ! MODE="xelatex-pdf" PDFBUILDER_VERBOSE="1" . "./scripts/pdfbuilder.sh"
    echo "|> [ERROR:] could not run the function [xelatex_pdf]. Exiting now..."
    return 1
fi
echo "|> [PASS]: successfully ran the function [xelatex_pdf]. Proceeding..."
}

ruleset

EOF

FROM alpine:3.24 AS relay
RUN "mkdir -p /app/artifacts/"
COPY --from=builder "/app/typeset/aux/danctfceppg-modelo.pdf" "/app/artifacts/aux/danctfceppg-modelo.pdf"
