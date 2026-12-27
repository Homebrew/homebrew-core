class Qttranslations < Formula
  desc "Qt translation catalogs"
  homepage "https://www.qt.io/"
  url "https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qttranslations-everywhere-src-6.12.1.tar.xz"
  mirror "https://qt.mirror.constant.com/archive/qt/6.12/6.12.1/submodules/qttranslations-everywhere-src-6.12.1.tar.xz"
  sha256 "5d537a0b849df9a0586fb20435ce232bc3e21e95025134f6ea8f5cc19622158a"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://code.qt.io/qt/qttranslations.git", branch: "dev"

  livecheck do
    formula "qtbase"
  end

  bottle do
    manifest_sha256 "16a135de334488adb0e61181530ba0bb4a0be5ef2e9b687089a42eb7612d77c3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e8fbb7b85de956e19336085f9077dca2148e6a0a076accf7b2087fc9ca777b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e8fbb7b85de956e19336085f9077dca2148e6a0a076accf7b2087fc9ca777b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "770abbd536b98027093a147f0a98c932aa319e9e79fa8d4ada80f4c4463dcec0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a5577393dba17fff8b25bf142675ffb8d28eb4dcde25b15588ecdab578bd0a8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8f9efa1c276fb12822c2a00a191fbb80f6dc797e08176b37e29dfaefd6395467"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "ninja" => :build
  depends_on "qtbase" => [:build, :test]
  depends_on "qttools" => :build

  deny_network_access!

  def install
    args = ["-DCMAKE_STAGING_PREFIX=#{prefix}"]
    args << "-DQT_NO_APPLE_SDK_AND_XCODE_CHECK=ON" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX, find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test VERSION 1.0.0 LANGUAGES CXX)
      find_package(Qt6 REQUIRED COMPONENTS Core)
      add_executable(test main.cpp)
      target_link_libraries(test PRIVATE Qt6::Core)
    CMAKE

    (testpath/"main.cpp").write <<~CPP
      #undef QT_NO_DEBUG
      #include <iostream>
      #include <QLibraryInfo>
      #include <QLocale>
      #include <QTranslator>

      int main(void) {
        QTranslator translator;
        Q_ASSERT(translator.load(QLocale::Spanish, "qt", "_", QLibraryInfo::path(QLibraryInfo::TranslationsPath)));
        std::cout << translator.translate("CloseButton", "Close Tab").toStdString();
        return 0;
      }
    CPP

    system "cmake", "-S", ".", "-B", "build"
    system "cmake", "--build", "build"
    assert_equal "Cerrar pestaña", shell_output("./build/test")
  end
end
