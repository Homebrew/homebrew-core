class Qttasktree < Formula
  desc "General purpose library for asynchronous task execution"
  homepage "https://www.qt.io/"
  url "https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qttasktree-everywhere-src-6.12.1.tar.xz"
  mirror "https://qt.mirror.constant.com/archive/qt/6.12/6.12.1/submodules/qttasktree-everywhere-src-6.12.1.tar.xz"
  sha256 "444dd860f83da3fadc69fd7d552307ee86f906ada46838c5b7538069784e7eef"
  license all_of: [
    { any_of: ["LGPL-3.0-only", "GPL-2.0-only", "GPL-3.0-only"] },
    "BSD-3-Clause", # *.cmake
  ]
  compatibility_version 1
  head "https://code.qt.io/qt/qttasktree.git", branch: "dev"

  livecheck do
    formula "qtbase"
  end

  bottle do
    manifest_sha256 "4378094cc5557400206ccbc5083581504c80a3c025aa2594cea8dbed64be287e"
    sha256 cellar: :any, arm64_golden_gate: "7ecfb1bddfdd50e64f25f594fcb70558bcba52c198734bc55241e4b4d4f212cb"
    sha256 cellar: :any, arm64_tahoe:       "e0e1c5d52d7e5b069a2e4fadbccf0590ca61f7506d3a1f2aa42a3f1902de7d62"
    sha256 cellar: :any, arm64_sequoia:     "67050923311ad5f6e977886e5fc9b5803a5059bbdc13f7cff0d2ab2c5f5a52ec"
    sha256 cellar: :any, arm64_linux:       "56110d38426a605af928f2e678a2c4713cd852fe2c258339bd2d4f6e3fe8bc89"
    sha256 cellar: :any, x86_64_linux:      "0f640de962babcd7a2bc745ad2b2961700da758bf68aef47231eac52f13d97e4"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "ninja" => :build
  depends_on "qtbase"

  deny_network_access!

  def install
    args = ["-DCMAKE_STAGING_PREFIX=#{prefix}"]
    args << "-DQT_NO_APPLE_SDK_AND_XCODE_CHECK=ON" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX, find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "tests/auto/threadfunction/tst_qthreadfunction.cpp"

    # Some config scripts will only find Qt in a "Frameworks" folder
    frameworks.install_symlink lib.glob("*.framework") if OS.mac?
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(tst_qthreadfunction LANGUAGES CXX)
      set(QT_NO_APPLE_SDK_AND_XCODE_CHECK ON)
      find_package(Qt6BuildInternals REQUIRED COMPONENTS STANDALONE_TEST)

      qt_internal_add_test(tst_qthreadfunction
        SOURCES
          #{pkgshare}/tst_qthreadfunction.cpp
        LIBRARIES
          Qt::TaskTree
      )
    CMAKE

    ENV["LC_ALL"] = "en_US.UTF-8"
    ENV["QT_QPA_PLATFORM"] = "minimal" if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    system "cmake", "-S", ".", "-B", "."
    system "cmake", "--build", "."
    system "./tst_qthreadfunction"
  end
end
