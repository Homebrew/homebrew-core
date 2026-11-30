class Qtwebview < Formula
  desc "Displays web content in a QML application"
  homepage "https://www.qt.io/"
  url "https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtwebview-everywhere-src-6.12.1.tar.xz"
  mirror "https://qt.mirror.constant.com/archive/qt/6.12/6.12.1/submodules/qtwebview-everywhere-src-6.12.1.tar.xz"
  sha256 "4b42a261247b0c6188216d026754c2c779f622a1e5cca5b863339e36c1332798"
  license all_of: [
    { any_of: ["LGPL-3.0-only", "GPL-2.0-only", "GPL-3.0-only"] },
    "BSD-3-Clause", # *.cmake
  ]
  compatibility_version 2
  head "https://code.qt.io/qt/qtwebview.git", branch: "dev"

  livecheck do
    formula "qtbase"
  end

  bottle do
    manifest_sha256 "7b5f8881fe85280ef5ebf11cdf849c96c8a635269a34935c2e4596dd429c7c3d"
    sha256 cellar: :any, arm64_golden_gate: "abe3de94afe97a43327ff5f464b656438cfa83ce0469be3c8c036f1f029b0e58"
    sha256 cellar: :any, arm64_tahoe:       "2e970d2e5a47ed3dfb5fb453ace980b83f0668abea31ec0f24740a4c329a2373"
    sha256 cellar: :any, arm64_sequoia:     "23efc7d576d910fb1fd064f53f383b174039f9be850ea3bb26f1da1ac82542c9"
    sha256 cellar: :any, arm64_linux:       "969b606b2e27009400018febd81b2c968f17f362bc40458f19439b8c743a9e8c"
    sha256 cellar: :any, x86_64_linux:      "a0f8cbb43b00fd572163a3902908b4191feaf922594dde0c9ac23e33786fbe0a"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build

  depends_on "qtbase"
  depends_on "qtdeclarative"
  depends_on "qtwebengine"

  on_macos do
    depends_on "qtpositioning"
    depends_on "qtwebchannel"
  end

  allow_network_access! :test

  def install
    args = ["-DCMAKE_STAGING_PREFIX=#{prefix}"]
    args << "-DQT_NO_APPLE_SDK_AND_XCODE_CHECK=ON" if OS.mac?
    args << "-DQT_NO_PACKAGE_VERSION_CHECK=TRUE" # TODO: remove once QtWebEngine 6.140.0 is available

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX, find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Some config scripts will only find Qt in a "Frameworks" folder
    frameworks.install_symlink lib.glob("*.framework") if OS.mac?
  end

  test do
    (testpath/"test.qml").write <<~QML
      import QtQml
      import QtQuick
      import QtWebView

      Item {
        WebView {
          anchors.fill: parent
          url: "https://brew.sh/"
        }
        Timer {
          interval: 2000
          running: true
          onTriggered: Qt.quit()
        }
      }
    QML

    ENV["LC_ALL"] = "en_US.UTF-8"
    ENV["QT_QPA_PLATFORM"] = "minimal"
    system formula_opt_bin("qtdeclarative")/"qml", "test.qml"
  end
end
