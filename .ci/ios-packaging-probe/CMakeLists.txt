cmake_minimum_required(VERSION 3.25)
project(citra LANGUAGES C OBJC)

# Match the project and target names consumed by .ci/ios.sh build.
add_executable(azahar_ios MACOSX_BUNDLE main.m)
set_target_properties(azahar_ios PROPERTIES
    OUTPUT_NAME Neroli
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "org.example.neroli-packaging-probe"
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
)
target_link_libraries(azahar_ios PRIVATE "-framework UIKit")
