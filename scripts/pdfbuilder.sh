#!/bin/sh

# Default xetex compiler directories
AUX_DIR="./typeset/aux"
OUT_DIR="./typeset/output"
SVG_DIR="./typeset/svg-inkscape"

# Markdown directories
MD_DIR="./typeset/markdown"
IN_DIR="./typeset/"

# Styles directories
STYLES_DIR="./typeset/pdfassets/styles"
STYLE="riceamasters"

# ====================================
# helper routines

function_scope_cleaner() {

    # unsets FUNCTION_SCOPE
    FUNCTION_SCOPE=""
    unset FUNCTION_SCOPE

}

pretty_printer() {
    # will always run because the script can only run if the pretty-printer was user-defined.
    if ! [ "${PDFBUILDER_VERBOSE}" = "1" ]; then
        echo "|> [WARNING]: the [PDFBUILDER_VERBOSE] pretty-printer variable was not set. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully found the [PDFBUILDER_VERBOSE] environment variable. Proceeding..."

    echo
    echo "==================="
    echo "|> Function scope: ${FUNCTION_SCOPE}"
    echo
}

clean() {

    # check if AUX_DIR exists, remove AUX_DIR.
    if ! ls -allhtr "${AUX_DIR}"; then
        echo "|> [ERROR]: AUX_DIR not found. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: found an AUX_DIR directory at [AUX_DIR=${AUX_DIR}]. Proceeding..."

    if ! rm -rf "${AUX_DIR}"; then
        echo "|> [ERROR]: could not remove [AUX_DIR=${AUX_DIR}]. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully removed [AUX_DIR=${AUX_DIR}]. Proceeding..."

    # check if OUT_DIR exists, remove OUT_DIR.
    if ! ls -allhtr "${OUT_DIR}"; then
        echo "|> [ERROR]: OUT_DIR not found. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: found an OUT_DIR directory at [OUT_DIR=${OUT_DIR}]. Proceeding..."

    if ! rm -rf "${OUT_DIR}"; then
        echo "|> [ERROR]: could not remove [OUT_DIR=${OUT_DIR}]. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully removed [OUT_DIR=${OUT_DIR}]. Proceeding..."

    # check if SVG_DIR exists, remove SVG_DIR.
     if ! ls -allhtr "${SVG_DIR}"; then
        echo "|> [ERROR]: SVG_DIR not found. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: found an SVG_DIR directory at [SVG_DIR=${SVG_DIR}]. Proceeding..."

    if ! rm -rf "${SVG_DIR}"; then
        echo "|> [ERROR]: could not remove [SVG_DIR=${SVG_DIR}]. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully removed [SVG_DIR=${SVG_DIR}]. Proceeding..."

}

# ====================================
# core routines



### ALWAYS_IDEMPOTENT
xelatex_create_dirs() {
    if [ "${XELATEX_CDVAR}" -eq "SXO" ]; then
        SLIDES_XELATEX_PATH="./typeset"
        XEPATH="${SLIDES_XELATEX_PATH}"
        export XEPATH

    elif [ "${XELATEX_CDVAR}" -eq "UXO" ]; then
        USUAL_XELATEX_PATH="./typeset/slides"
        XEPATH="${USUAL_XELATEX_PATH}"
        export XEPATH
    fi


    # if variable XEPATH is not empty,
    # AND its path is found from the current directory
    if [ -z "${XEPATH}" ] && [ -d "${XEPATH}" ]; then

        ## Create aux directory
        if ! [ -d "${XEPATH}/aux" ]; then
            mkdir -p "${XEPATH}/aux"
        fi
        echo "|> [${XEPATH}/aux] directory created with success. Proceeding..."

        ## Create svg directory
        if ! [ -d "${XEPATH}/svg" ]; then
            mkdir -p "${XEPATH}/svg"
        fi
        echo "|> [${XEPATH}/svg] directory created with success. Proceeding..."

        ## Create output directory
        if ! [ -d "${XEPATH}/output" ]; then
            mkdir -p "${XEPATH}/output"
        fi
        echo "|> [${XEPATH}/output] directory created with success. Proceeding..."
    fi
}




xelatex_version() {

    # Define function scope for Function [pretty-printer]
    FUNCTION_SCOPE="XELATEX_VERSION"

    pretty_printer

    xelatex -v
    echo
    echo "==================="
    echo && echo

    # Cleans up the function scope for Function [pretty-printer]
    function_scope_cleaner


}

# in-between build artifact function,
# used by the [xelatex_pdf] function below
douga_artifact() {

TEXFILE_TO_INGEST="./typeset/danctfceppg-modelo.tex"
IN_BETWEEN_BUILD_ART="./artifacts/buildaxela.sh"
DOUGA_OUTPUT_DIRECTORY="./typeset/aux/"

xelatex \
    -interaction=nonstopmode \
    -file-line-error \
    -shell-escape \
    -recorder \
    -output-directory="${DOUGA_OUTPUT_DIRECTORY}" \
    "${TEXFILE_TO_INGEST}"

# (
# cat <<-EOF
#
# #!/bin/sh
#
# xelatex \
#     -interaction=nonstopmode \
#     -file-line-error \
#     -shell-escape \
#     -recorder \
#     -output-directory="${DOUGA_OUTPUT_DIRECTORY}" \
#     "${TEXFILE_TO_INGEST}"
#
# EOF
# ) | tee ${IN_BETWEEN_BUILD_ART} && \
#     chmod +x "${IN_BETWEEN_BUILD_ART}"

echo

}


# ===========
# slides with xelatex
xelatex_slides_pdf() {

    TEXFILE_TO_INGEST="./typeset/slides/presentation.tex"

    # Define function scope for Function [pretty-printer]
    FUNCTION_SCOPE="XELATEX_SLIDES_PDF"
    pretty_printer

    # Create ./typeset/output, ./typeset/aux, ./typeset/svg directories
    if ! xelatex_create_dirs; then
        echo
        echo "|> [ERROR]: It was not possible to run the function [xelatex_create_dirs] to create directories before compiling. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully created directories before compiling. Proceeding..."

    # Print xelatex version
    if ! xelatex_version; then
        echo
        echo "|> [ERROR]: it was not possible to run the function [xelatex_version] and print xelatex version. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully printed xelatex version. Proceeding..."

    # Create the in-between file
    mkdir -p "./artifacts"

    # create the in-between build artifact
    if ! douga_artifact; then
        echo "|> [ERROR]: it was not possible to run xelatex nonstop mode. . Exiting now..."
        return 1
        fi
    echo "|> [PASS]: successfully ran xelatex nonstop mode. Proceeding..."
    echo

    TEXFILE_TO_INGEST="./typeset/danctfceppg-modelo.tex"
    DOUGA_OUTPUT_DIRECTORY="./typeset/slides/aux/"

xelatex \
    -interaction=nonstopmode \
    -file-line-error \
    -shell-escape \
    -recorder \
    -output-directory="${DOUGA_OUTPUT_DIRECTORY}" \
    "${TEXFILE_TO_INGEST}"

    # Check if file was succesffully generated
    if ! ls -allhtr "${TEXFILE_TO_INGEST}"; then
        echo "|> [ERROR]: the file [TEXFILE_TO_INGEST=${TEXFILE_TO_INGEST}] was not found at the provided path. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully compiled the .tex file and created a .PDF file with xelatex. Proceeding..."


    # Cleans up the function scope for Function [pretty-printer]
    if ! function_scope_cleaner; then
        echo "[ERROR]: function call to [function_scope_cleaner] has failed. Requester: [xelatex_pdf] function. Exiting now..."
        return 1
    fi
    echo "[PASS]: successfully ran [function_scope_cleaner]. Requester: [xelatex_pdf] function. Proceeding..."
}


# ===========
# xelatex

install_deps_xelatex() {
# Install the basic required dependencies to run tex/xelatex
apk upgrade --no-cache &&
    apk update && \

(
cat <<HMM
http://dl-cdn.alpinelinux.org/alpine/edge/main
http://dl-cdn.alpinelinux.org/alpine/edge/community
http://dl-cdn.alpinelinux.org/alpine/edge/testing
HMM
) > /etc/apk/repositories && \

apk add --no-cache \
    texlive  \
    icu-data-full  \
    texlive-dvi  \
    texmf-dist-fontsrecommended \
    texlive-xetex

}

xelatex_pdf() {
    TEXFILE_TO_INGEST="./typeset/danctfceppg-modelo.tex"
    IN_BETWEEN_BUILD_ART="./artifacts/buildaxela.sh"

    # Define function scope for Function [pretty-printer]
    FUNCTION_SCOPE="XELATEX_PDF"
    pretty_printer

    # Create ./typeset/output, ./typeset/aux, ./typeset/svg directories
    if ! xelatex_create_dirs; then
        echo
        echo "|> [ERROR]: It was not possible to run the function [create_dirs] to create directories before compiling. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully created directories before compiling. Proceeding..."

    # Print xelatex version
    if ! xelatex_version; then
        echo
        echo "|> [ERROR]: it was not possible to run the function [xelatex_version] and print xelatex version. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully printed xelatex version. Proceeding..."

    # Create the in-between file
    mkdir -p "./artifacts"


    ### # create the in-between build artifact
    ### if ! douga_artifact; then
    ###     echo "|> [ERROR]: It was not possible to create [IN_BETWEEN_BUILD_ART=${IN_BETWEEN_BUILD_ART}]. Exiting now..."
    ###     return 1
    ###     fi
    ### echo "|> [PASS]: successfully created [IN_BETWEEN_BUILD_ART=${IN_BETWEEN_BUILD_ART}]. Proceeding..."
    ### echo

    ### # Run in-between file
    ### if ! /bin/sh -c "${IN_BETWEEN_BUILD_ART}" ; then
    ###     echo "|> [ERROR]: It was not possible to run in-between file [IN_BETWEEN_BUILD_ART=${IN_BETWEEN_BUILD_ART}] and compile .tex files using xelatex. Exiting now..."
    ###     return 1
    ### fi
    ### echo "|> [PASS]: there were no errors raised by the xelatex compiler. Proceeding..."


    # create the in-between build artifact
    if ! douga_artifact; then
        echo "|> [ERROR]: it was not possible to run xelatex nonstop mode. . Exiting now..."
        return 1
        fi
    echo "|> [PASS]: successfully ran xelatex nonstop mode. Proceeding..."
    echo

    # Check if file was succesffully generated
    if ! ls -allhtr "${TEXFILE_TO_INGEST}"; then
        echo "|> [ERROR]: the file [TEXFILE_TO_INGEST=${TEXFILE_TO_INGEST}] was not found at the provided path. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully compiled the .tex file and created a .PDF file with xelatex. Proceeding..."


    # Cleans up the function scope for Function [pretty-printer]
    if ! function_scope_cleaner; then
        echo "[ERROR]: function call to [function_scope_cleaner] has failed. Requester: [xelatex_pdf] function. Exiting now..."
        return 1
    fi
    echo "[PASS]: successfully ran [function_scope_cleaner]. Requester: [xelatex_pdf] function. Proceeding..."

}


# ===========
# context
install_deps_context() {
echo
}
context_pdf() {
echo
}

# ===========
# pandoc
install_deps_pandoc() {
echo

pandoc_pdf() {
    # Define function scope for Function [pretty-printer]
    FUNCTION_SCOPE="XELATEX_PDF"
    PANDOC_VERSION_ART_FILE="./artifacts/pandoc-version.txt"
    pretty_printer

    if ! (
        pandoc --version \
        | head -1 \
        | cut -d ' ' -f2 \
        | cut -d '.' -f1 \
        > "${PANDOC_VERSION_ART_FILE}"
    ); then
    echo "|> [ERROR]: could not print pandoc version. Exiting now..."
    return 1
    fi

    if ! ls -allhtr "${PANDOC_VERSION_ART_FILE}"; then
        echo "|> [ERROR]: file ["${PANDOC_VERSION_ART_FILE}"] does not exist. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: successfully found the file ["${PANDOC_VERSION_ART_FILE}"]. Proceeding..."
    PANDOC_VERSION=$(cat "${PANDOC_VERSION_ART_FILE}")

    rm "${PANDOC_VERSION_ART_FILE}"

    if [ "${PANDOC_VERSION}" -eq "2" ]; then
        SMART=-smart;
    else
        SMART=--smart;
    fi

    # Cleans up the function scope for Function [pretty-printer]
    if ! function_scope_cleaner; then
        echo "[ERROR]: function call to [function_scope_cleaner] has failed. Requester: [pandoc_pdf] function. Exiting now..."
        return 1
    fi
    echo "[PASS]: successfully ran [function_scope_cleaner]. Requester: [pandoc_pdf] function. Proceeding..."

}


# ===========
# agda
install_deps_agda() {
echo
}

agda_pdf() {
echo
}




print_usage() {
    cat <<-END >&2
USAGE: pdfbuilder.sh [-options]
                - clean
                - xelatex-version
                - xelatex-pdf
                - install-deps
                - version
                - help
eg,
MODE="clean"            . ./scripts/pdfbuilder.sh   # clean intermediate compiler files
MODE="xelatex-version"  . ./scripts/pdfbuilder.sh   # shows current xelatex version
MODE="xelatex-pdf"      . ./scripts/pdfbuilder.sh   # compile the .tex project with xelatex and create a pdf.
MDOE="install-deps"     . ./scirpts/pdfbuilder.sh   # function helper to install dependencies on the containerfile
MODE="version"          . ./scripts/pdfbuilder.sh   # shows script version
MODE="help"             . ./scripts/pdfbuilder.sh   # shows this help message

See the man page and example file for more info.

END

}

# Check the argument passed from the command line
if ! [ -z "${PDFBUILDER_VERBOSE}" ] && [ "${PDFBUILDER_VERBOSE}" = "1" ]; then
    PDFBUILDER_VERBOSE="1" && export PDFBUILDER_VERBOSE;

    if ! env | grep "PDFBUILDER_VERBOSE"; then
        echo "|> [WARNING]: the [PDFBUILDER_VERBOSE] pretty-printer variable was not set. Exiting now..."
        return 1
    fi
    echo "|> [PASS]: the [PDFBUILDER_VERBOSE] pretty-printer variable was set with success. Proceeding..."
fi




if ! [ -z "${MODE}" ] &&
    [ "${MODE}" = "clean" ] ||
    [ "${MODE}" = "xelatex-version" ] ||
    [ "${MODE}" = "xelatex-pdf" ] ||
    [ "${MODE}" = "context-pdf" ] ||
    [ "${MODE}" = "pandoc-pdf" ] ||
    [ "${MODE}" = "agda-pdf" ] ||
    [ "${MODE}" = "install-deps-xelatex" ] ||
    [ "${MODE}" = "install-deps-context" ] ||
    [ "${MODE}" = "install-deps-pandoc" ] ||
    [ "${MODE}" = "install-deps-agda" ] ||
    [ "${MODE}" = "xelatex-slides-pdf" ] ||
    [ "${MODE}" = "help" ] ||
    [ "${MODE}" = "version" ]; then
    case "${MODE}" in
    "clean") clean ;;
    "xelatex-version") xelatex_version ;;
    "xelatex-pdf") xelatex_pdf ;;
    "context-pdf") context_pdf ;;
    "pandoc-pdf") pandoc_pdf ;;
    "agda-pdf") agda_pdf ;;
    "install-deps-xelatex") install_deps_xelatex;;
    "install-deps-context") install_deps_context;;
    "install-deps-context") install_deps_pandoc;;
    "install-deps-context") install_deps_agda;;
    "xelatex-slides-pdf") xelatex_slides_pdf;;
    *)
        echo
        echo "[ERROR]: Invalid option. Please specify one of: install-deps, xelatex-pdf, xelatex-version, clean"
        print_usage
        ;;
    esac

elif [ "${MODE}" = "help" ] || [ "${MODE}" = "-h" ] || [ "${MODE}" = "--help" ]; then
    print_usage
elif [ "${MODE}" = "version" ] || [ "${MODE}" = "-v" ] || [ "${MODE}" = "--version" ]; then
    printf "\n|> Version: pdfbuilder 1.0.0"
else
    echo "function not found. NOTHING TO BE DONE."
    # echo "[ERROR]: Invalid option. Please specify one of: install-deps, xelatex-pdf, xelatex-version, clean"
    # print_usage
fi

