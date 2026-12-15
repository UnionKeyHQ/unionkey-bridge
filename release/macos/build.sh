#!/bin/sh

# export VERSION='0.0.0'

if [ -z "$VERSION" ]; then
    echo "Env: VERSION is empty!"
    exit -1
fi

echo "Build for version $VERSION"

# export APPLE_DEVELOPER_CERTIFICATE_ID=0

# setup
rm -rf target
mkdir target
rm -rf output
mkdir output

# uninstaller
# - copy over
cp -r uninstaller target/
mkdir -p target/uninstaller/pkg
chmod +x target/uninstaller/scripts
cp ./logo.png target/uninstaller/resources/UnionKey.png
# - patch info
sed -i -e "s/VERSION/$VERSION/g" target/uninstaller/Distribution
# - build package
pkgbuild \
    --identifier "so.unionkey.bridge" \
    --version "${VERSION}" \
    --scripts "target/uninstaller/scripts" \
    --nopayload \
    "target/uninstaller/pkg/so.unionkey.bridge.uninstall.pkg"
# - build product
productbuild \
    --distribution "target/uninstaller/Distribution" \
    --resources "target/uninstaller/resources" \
    --package-path "target/uninstaller/pkg" \
    "target/so.unionkey.bridge.uninstall.pkg"
# - sign
# mv target/so.unionkey.bridge.uninstall.pkg target/so.unionkey.bridge.uninstall_raw.pkg
# productsign \
#     --sign "Developer ID Installer: ${APPLE_DEVELOPER_CERTIFICATE_ID}" \
#     "target/so.unionkey.bridge.uninstall_raw.pkg" \
#     "target/so.unionkey.bridge.uninstall.pkg"
# pkgutil --check-signature "target/so.unionkey.bridge.uninstall.pkg"
# - output
cp target/so.unionkey.bridge.uninstall.pkg output/so.unionkey.bridge.uninstall.pkg

# installer
# - copy over
cp -r installer target/
mkdir -p target/installer/pkg
chmod +x target/installer/scripts
cp ./logo.png target/installer/resources/UnionKey.png
cp target/so.unionkey.bridge.uninstall.pkg target/installer/payload/Applications/Utilities/UnionKey\ Bridge/
chmod +x input_files/unionkeyd_darwin_*
binary="target/installer/payload/Applications/Utilities/UnionKey Bridge/unionkeyd"
lipo -create input_files/unionkeyd_darwin_amd64 input_files/unionkeyd_darwin_arm64 -output "$binary" || exit 1
lipo "$binary" -verify_arch arm64 x86_64 || exit 1
chmod 755 "$binary"
codesign --verify "$binary" || codesign -f -s - "$binary" || exit 1
codesign --verify --all-architectures "$binary" || exit 1
# - patch info
sed -i -e "s/VERSION/$VERSION/g" target/installer/Distribution
# - build package
pkgbuild \
    --identifier "so.unionkey.bridge" \
    --version "${VERSION}" \
    --scripts "target/installer/scripts" \
    --root "target/installer/payload" \
    "target/installer/pkg/so.unionkey.bridge.install.pkg"
# - build product
productbuild \
    --distribution "target/installer/Distribution" \
    --resources "target/installer/resources" \
    --package-path "target/installer/pkg" \
    "target/so.unionkey.bridge.install.pkg"
# - sign product
# mv target/so.unionkey.bridge.install.pkg target/so.unionkey.bridge.install_raw.pkg
# productsign \
#     --sign "Developer ID Installer: ${APPLE_DEVELOPER_CERTIFICATE_ID}" \
#     "target/so.unionkey.bridge.install_raw.pkg" \
#     "target/so.unionkey.bridge.install.pkg"
# pkgutil --check-signature "target/so.unionkey.bridge.install.pkg"
# - output
cp target/so.unionkey.bridge.install.pkg output/so.unionkey.bridge.install.pkg

# cleanup
rm -rf target
