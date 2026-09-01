#!/usr/bin/env bash

    #####################################################################
    ##                 __            __ _ ___________                  ##
    ##                 \ \          / /| |____   ____|                 ##
    ##                  \ \        / / | |    | |                      ##
    ##                   \ \  /\  / /  | |    | |                      ##
    ##                    \ \/  \/ /   | |    | |                      ##
    ##                     \  /\  /    | |    | |                      ##
    ##                      \/  \/     |_|    |_|                      ##
    ##                                                                 ##
    ##                        Wiimms ISO Tools                         ##
    ##                      https://wit.wiimm.de/                      ##
    ##                                                                 ##
    #####################################################################
    ##                                                                 ##
    ##   This file is part of the WIT project.                         ##
    ##   Visit https://wit.wiimm.de/ for project details and sources.  ##
    ##                                                                 ##
    ##   Copyright (c) 2009-2021 by Dirk Clemens <wiimm@wiimm.de>      ##
    ##                                                                 ##
    #####################################################################
    ##                                                                 ##
    ##   This file uninstalls the distribution.                        ##
    ##                                                                 ##
    #####################################################################


#------------------------------------------------------------------------------

set -u

BASE_PATH="/usr/local"
BIN_PATH="$BASE_PATH/bin"
SHARE_PATH="$BASE_PATH/share/wit"

BIN_FILES=(
    wit
    wwt
    wdf
    wfuse
    wdf-cat
    wdf-dump
)

#------------------------------------------------------------------------------
# Root / sudo
#------------------------------------------------------------------------------

if [[ "$(id -u)" != "0" ]]
then
    echo "*** need root privileges to uninstall => trying sudo"
    exec sudo "$0" "$@"
fi

#------------------------------------------------------------------------------
# Find installed files
#------------------------------------------------------------------------------

found=0

echo
echo "Wiimms ISO Tools uninstaller"
echo "============================="
echo
echo "The following files will be removed:"
echo

for f in "${BIN_FILES[@]}"
do
    path="$BIN_PATH/$f"

    if [[ -e "$path" || -L "$path" ]]
    then
        echo "  $path"
        found=1
    fi
done

if [[ -d "$SHARE_PATH" ]]
then
    echo "  $SHARE_PATH/"
    found=1
fi

if (( !found ))
then
    echo "No WIT installation was found in the expected locations."
    exit 0
fi

echo

#------------------------------------------------------------------------------
# Confirmation
#------------------------------------------------------------------------------

read -r -p "Remove these files? [y/N] " answer

case "$answer" in
    y|Y|yes|YES)
        ;;
    *)
        echo "Uninstall cancelled."
        exit 0
        ;;
esac

#------------------------------------------------------------------------------
# Remove binaries
#------------------------------------------------------------------------------

echo
echo "*** Removing WIT binaries..."

for f in "${BIN_FILES[@]}"
do
    path="$BIN_PATH/$f"

    if [[ -e "$path" || -L "$path" ]]
    then
        echo "    rm -f $path"
        rm -f -- "$path"
    fi
done

#------------------------------------------------------------------------------
# Remove shared data
#------------------------------------------------------------------------------

if [[ -d "$SHARE_PATH" ]]
then
    echo "*** Removing WIT data directory..."
    echo "    rm -rf $SHARE_PATH"
    rm -rf -- "$SHARE_PATH"
fi

#------------------------------------------------------------------------------
# Verify
#------------------------------------------------------------------------------

echo
echo "*** Verifying uninstall..."

remaining=0

for f in "${BIN_FILES[@]}"
do
    path="$BIN_PATH/$f"

    if [[ -e "$path" || -L "$path" ]]
    then
        echo "WARNING: still exists: $path"
        remaining=1
    fi
done

if [[ -e "$SHARE_PATH" ]]
then
    echo "WARNING: still exists: $SHARE_PATH"
    remaining=1
fi

echo

if ((remaining))
then
    echo "*** Uninstall completed with warnings."
    exit 1
else
    echo "*** Wiimms ISO Tools has been completely removed from the system."
fi

exit 0
