class Qtimageformats < Formula
  desc "Plugins for additional image formats: TIFF, MNG, TGA, WBMP"
  homepage "https://www.qt.io/"
  url "https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtimageformats-everywhere-src-6.12.1.tar.xz"
  mirror "https://qt.mirror.constant.com/archive/qt/6.12/6.12.1/submodules/qtimageformats-everywhere-src-6.12.1.tar.xz"
  sha256 "20a40732228cf0734c5b2335d4a816c1cab97dcdcc6d13073c0b1065e1c6c608"
  license all_of: [
    { any_of: ["LGPL-3.0-only", "GPL-2.0-only", "GPL-3.0-only"] },
    "BSD-3-Clause", # *.cmake
  ]
  revision 1
  compatibility_version 1
  head "https://code.qt.io/qt/qtimageformats.git", branch: "dev"

  livecheck do
    formula "qtbase"
  end

  bottle do
    manifest_sha256 "864bb8888a7cd041faf5fa508a829911c9a7300d66f73532ea432586d53e9a36"
    sha256 cellar: :any, arm64_golden_gate: "f4c2bd744536ac1c689d26549698563dc02b70c2d535f7a8a45d9c35af52921a"
    sha256 cellar: :any, arm64_tahoe:       "c703f8290da70f0dc40b439653c57c46b7960890240df462fe14a24deff51d54"
    sha256 cellar: :any, arm64_sequoia:     "609b92c60f2259be5b458fc0d7a2fabeacfa2790c31dc74d9c7073b4cbf36be9"
    sha256 cellar: :any, arm64_linux:       "97db44131999603b178da203fc25fd9f14a23cdfe2608f6123015a60a1a0d939"
    sha256 cellar: :any, x86_64_linux:      "6241e0a9303c05edc415f99551f4afff8d666b3c1b43427a404f1999e0f041d3"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "ninja" => :build
  depends_on "pkgconf" => :test

  depends_on "libtiff"
  depends_on "qtbase"
  depends_on "webp"

  on_linux do
    depends_on "jasper"
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    rm_r("src/3rdparty")

    args = %W[
      -DCMAKE_STAGING_PREFIX=#{prefix}
      -DFEATURE_system_tiff=ON
      -DFEATURE_system_webp=ON
    ]
    args << if OS.mac?
      "-DQT_NO_APPLE_SDK_AND_XCODE_CHECK=ON"
    else
      "-DFEATURE_jasper=ON" # macOS can use Apple ImageIO Framework instead
    end

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX, find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Some config scripts will only find Qt in a "Frameworks" folder
    frameworks.install_symlink lib.glob("*.framework") if OS.mac?
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test VERSION 1.0.0 LANGUAGES CXX)
      find_package(Qt6 REQUIRED COMPONENTS Gui)
      add_executable(test main.cpp)
      target_link_libraries(test PRIVATE Qt6::Gui)
    CMAKE

    (testpath/"test.pro").write <<~QMAKE
      QT      += gui
      TARGET   = test
      CONFIG  += console
      CONFIG  -= app_bundle
      TEMPLATE = app
      SOURCES += main.cpp
    QMAKE

    (testpath/"main.cpp").write <<~CPP
      #undef QT_NO_DEBUG
      #include <QImageReader>

      int main(void) {
        const auto &list = QImageReader::supportedImageFormats();
        Q_ASSERT(list.contains("icns"));
        Q_ASSERT(list.contains("jp2"));
        Q_ASSERT(list.contains("tga"));
        Q_ASSERT(list.contains("tif"));
        Q_ASSERT(list.contains("tiff"));
        Q_ASSERT(list.contains("wbmp"));
        Q_ASSERT(list.contains("webp"));
      #ifdef __APPLE__
        Q_ASSERT(list.contains("heic"));
        Q_ASSERT(list.contains("heif"));
      #endif
        return 0;
      }
    CPP

    ENV["LC_ALL"] = "en_US.UTF-8"
    ENV["QT_QPA_PLATFORM"] = "minimal"

    system "cmake", "-S", ".", "-B", "cmake"
    system "cmake", "--build", "cmake"
    system "./cmake/test"

    ENV.delete "CPATH" if OS.mac?
    mkdir "qmake" do
      system formula_opt_bin("qtbase")/"qmake", testpath/"test.pro"
      system "make"
      system "./test"
    end

    flags = shell_output("pkgconf --cflags --libs Qt6Gui").chomp.split
    system ENV.cxx, "-std=c++17", "main.cpp", "-o", "test", *flags
    system "./test"
  end
end
