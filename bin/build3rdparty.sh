#!/bin/sh

dicom3tools_ver="1.00.snapshot.20240118131615"
DCMTK_ver="3.6.8"

check_required_commands() {
    local missing="" cmd

    for cmd in "$@"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing="$missing $cmd"
        fi
    done

    if [ -n "$missing" ]; then
        missing=${missing# }

        cat >&2 <<EOF
Error: Missing required commands: $missing

Please install them using your system's package manager, for example:
  Debian/Ubuntu: sudo apt install $missing
  Fedora/RHEL:   sudo dnf install $missing
EOF
        exit 1
    fi
}

check_required_commands wget cmake imake make bison flex
echo "All required commands are available."

mkdir -p third_party/dicom3tools/{appsrc,dcmtk-"$DCMTK_ver",libsrc/{include,lib}}

wget -c http://www.dclunie.com/dicom3tools/workinprogress/dicom3tools_"$dicom3tools_ver".tar.bz2
tar xvjpf dicom3tools_"$dicom3tools_ver".tar.bz2
cd dicom3tools_"$dicom3tools_ver"
sh Configure
imake -I./config -DOptimizeLevel=-O2
make World CPLUSPLUS_OPTIONS="-fPIC"
cd ..
cp dicom3tools_"$dicom3tools_ver"/libsrc/lib/{libdctl.a,libdlcl.a,libgener.a} third_party/dicom3tools/libsrc/lib
cp dicom3tools_"$dicom3tools_ver"/appsrc/dcfile/{dcdump.*,dciodvfy.*} third_party/dicom3tools/appsrc
cp -r dicom3tools_"$dicom3tools_ver"/libsrc/include/{dctool,generic,locale,pixeldat} third_party/dicom3tools/libsrc/include
rm -rf dicom3tools_"$dicom3tools_ver"

wget -c https://github.com/DCMTK/dcmtk/archive/refs/tags/DCMTK-"$DCMTK_ver".tar.gz
tar xvzpf DCMTK-"$DCMTK_ver".tar.gz
mkdir dcmtk-"$DCMTK_ver"-build/
cd dcmtk-"$DCMTK_ver"-build/
cmake ../dcmtk-DCMTK-"$DCMTK_ver"
make -j8
cd ..
cp dcmtk-"$DCMTK_ver"-build/bin/{echoscu,storescp,storescu} third_party/dicom3tools/dcmtk-"$DCMTK_ver"
rm -rf dcmtk-DCMTK-"$DCMTK_ver" dcmtk-"$DCMTK_ver"-build/
