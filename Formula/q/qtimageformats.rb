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
    manifest_sha256 "53848b42c02b3f1074e3ae9944c0851d7e66b136f7975e194f3b2bbf498c5780"
    sha256 cellar: :any, arm64_golden_gate: "def18dd1ef267d8f93ec3fcf3b6b85947ce3518150ef5ac0041ff4390dc61f3f"
    sha256 cellar: :any, arm64_tahoe:       "83078cd81d87e909c5ec06b79cc30cec45d688c47d0ec038b9af434c1768469a"
    sha256 cellar: :any, arm64_sequoia:     "e360a485a0c9f56a72d26878cfa7b7c0a117ea59255b695c75402f716f5cdef5"
    sha256 cellar: :any, arm64_linux:       "c4474809d06cf4cfa78d66a666cff61c5a98e2880750e881c58372e674a51f13"
    sha256 cellar: :any, x86_64_linux:      "328d79b33ea1191da5b27230df1e95b6f18339c3a8bce505605b13fc78b8618a"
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
