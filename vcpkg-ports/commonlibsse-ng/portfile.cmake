vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO alandtse/CommonLibSSE-NG
    REF v15.5.0
    SHA512 e97208e043e653469c0fe7d4b2dfe3c0428bf3f2f360f618e07697c93f98757fa18e4d581de549e4119779133352f9a97590ccfbd7d37f2bff7a7dd0208ff380
    HEAD_REF ng
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        -DBUILD_TESTS=OFF
        -DCOMMONLIB_ENABLE_IPO=OFF
        -DSKSE_SUPPORT_PATCH_SAFETY=OFF
        -DSKSE_SUPPORT_XBYAK=OFF
        -DENABLE_SKYRIM_VR=OFF
)

vcpkg_cmake_install()

vcpkg_cmake_config_fixup(
    PACKAGE_NAME CommonLibSSE
    CONFIG_PATH lib/cmake/CommonLibSSE
)

vcpkg_copy_pdbs()

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
)

vcpkg_install_copyright(
    FILE_LIST
        "${SOURCE_PATH}/COPYING.txt"
        "${SOURCE_PATH}/EXCEPTIONS.md"
)
