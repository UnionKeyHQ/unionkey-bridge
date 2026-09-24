#!/bin/sh

# export VERSION='0.0.0'

if [ -z "$VERSION" ]; then
    echo "Env: VERSION is empty!"
    exit -1
fi

echo "Build for version $VERSION"

# setup
rm -rf target
mkdir target
rm -rf output
mkdir output

build_package() {

    # parms
    type=$1
    arch=$2

    # work dir
    mkdir -p ./target/$type/$arch

    # package source
    mkdir ./target/$type/$arch/package_root
    install -D -m 0755 ./input_files/unionkeyd_linux_$arch ./target/$type/$arch/package_root/usr/bin/unionkeyd
    install -D -m 0644 ./unionkey.rules ./target/$type/$arch/package_root/lib/udev/rules.d/50-unionkey.rules
    install -D -m 0644 ./unionkeyd.service ./target/$type/$arch/package_root/usr/lib/systemd/system/unionkeyd.service
    cd ./target/$type/$arch/package_root
    rm -f ../unionkey-bridge-$VERSION-$arch.tar.xz
    tar -c -J -f ../unionkey-bridge-$VERSION-$arch.tar.xz ./usr ./lib
    cd ../../../../

    # package build
    if [ "$type" = "deb" ]; then
        type_options='--deb-compression xz'
    fi

    if [ "$type" = "rpm" ]; then
        type_options='--rpm-compression xz'
    fi

    fpm \
        -s tar \
        -t $type \
        -a $arch \
        -n unionkey-bridge \
        -v $VERSION \
        -d systemd \
        -p unionkey-bridge-$VERSION-$arch.$type \
        $type_options \
        --license "LGPL-3.0" \
        --vendor "UnionKey Ltd." \
        --description "Communication daemon for UnionKey Devices" \
        --maintainer "UnionKey <dev@unionkey.io>" \
        --url "https://unionkey.io/" \
        --category "Productivity/Security" \
        --before-install ./fpm.before-install.sh \
        --after-install ./fpm.after-install.sh \
        --before-upgrade ./fpm.before-remove.sh \
        --after-upgrade ./fpm.after-install.sh \
        --before-remove ./fpm.before-remove.sh \
        --after-remove ./fpm.after-remove.sh \
        ./target/$type/$arch/unionkey-bridge-$VERSION-$arch.tar.xz

    mv unionkey-bridge-$VERSION-$arch.$type ./output/
}

# main
build_package "deb" "amd64"
build_package "deb" "i386"
build_package "deb" "arm64"
build_package "deb" "armhf"
build_package "deb" "arm"

build_package "rpm" "amd64"
build_package "rpm" "i386"
build_package "rpm" "arm64"
build_package "rpm" "armhf"
build_package "rpm" "arm"

# cleanup
rm -rf target
