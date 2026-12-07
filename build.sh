#!/bin/sh

set -e

root="${PWD}"
stage="${root}/build/bin"
install="${root}/build/install"

rm -rf "${install}" "${stage}" output/toolset.tar.gz
mkdir -p "${install}" "${stage}" output

echo "[info] Building..."

cmake -B build/cmake -S llvm-project/llvm -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DLLVM_INCLUDE_TESTS=OFF \
    -DLLVM_STATIC_LINK_CXX_STDLIB=ON \
    -DCMAKE_SKIP_INSTALL_RPATH=ON \
    -DLLVM_TARGETS_TO_BUILD="AArch64;X86" \
    -DLLVM_ENABLE_PROJECTS="lld" \
    -DLLVM_TOOL_LLVM_DRIVER_BUILD=ON \
    -DLLVM_DISTRIBUTION_COMPONENTS="dsymutil;lld;llvm-libtool-darwin;llvm-lipo;llvm-objcopy" \
    -DCMAKE_EXE_LINKER_FLAGS=-static \
    -DCMAKE_INSTALL_PREFIX="${install}"

cmake --build build/cmake -j "$(nproc --all)" \
    -t install-llvm-driver-stripped

echo "[info] Staging..."

# LLVM_TOOL_LLVM_DRIVER_BUILD creates a busybox-style driver (bin/llvm) that dispatches
# based on argv[0]
cp "${install}/bin/llvm" "${stage}/"
for file in dsymutil ld64.lld lipo llvm-objcopy; do
    ln -s llvm "${stage}/${file}"
done

# swift-build assumes we have an Apple-flavored librarian for Apple platforms
# (https://github.com/swiftlang/swift-build/blob/b2433e74e/Sources/SWBCore/SpecImplementations/Tools/LinkerTools.swift#L1735)
# but allows us to override this assumption if we explicitly provide the name llvm-lib (look a few lines above in that file).
# this can't be a symlink because the driver would interpret llvm-lib as `llvm <subcommand>`.
cp "${root}/resources/llvm-lib" "${stage}/"

echo "[info] Packaging..."

tar czvf output/toolset.tar.gz -C build bin
