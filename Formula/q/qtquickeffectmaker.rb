class Qtquickeffectmaker < Formula
  desc "Tool to create custom Qt Quick shader effects"
  homepage "https://www.qt.io/"
  url "https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtquickeffectmaker-everywhere-src-6.12.1.tar.xz"
  mirror "https://qt.mirror.constant.com/archive/qt/6.12/6.12.1/submodules/qtquickeffectmaker-everywhere-src-6.12.1.tar.xz"
  sha256 "9dad8295b7bdd1bdb02a2d25f6c9dafb2d4bcdfcbf4de78fc0879f09f1933cb1"
  license all_of: [
    { "GPL-3.0-only" => { with: "Qt-GPL-exception-1.0" } },
    "BSD-3-Clause", # BlurHelper.qml
  ]
  compatibility_version 1
  head "https://code.qt.io/qt/qtquickeffectmaker.git", branch: "dev"

  livecheck do
    formula "qtbase"
  end

  bottle do
    manifest_sha256 "f7965f1e6f240a45e4f823823c45f5d7a66d920058d9096a0a65d417748e2ad9"
    sha256 cellar: :any, arm64_golden_gate: "8defce3759d81f5f7359f9f1bc0f3b939f925d8496d1e50e3ca3dbb00af5d4e1"
    sha256 cellar: :any, arm64_tahoe:       "ef445d66b58c66143bef94c9ff4aaba2864b5a3dc4f452b941ff2b84e9336eab"
    sha256 cellar: :any, arm64_sequoia:     "37bcff9961895c6e9922988e24789d3cea236717ebdc4f33b43bc467553538e2"
    sha256 cellar: :any, arm64_linux:       "4ef90fcf72077324fe80f4f1ef8b811fe2454ca8f47deaa970707ef26ba6c38f"
    sha256 cellar: :any, x86_64_linux:      "566d849a8619cab818d0101be44bbc22b3811373bfcbfb447b49967b61b3be07"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build

  depends_on "qtbase"
  depends_on "qtdeclarative"
  depends_on "qtquick3d"
  depends_on "qtshadertools"

  deny_network_access!

  def install
    # FIXME: app bundle is broken as CFBundleExecutable doesn't match after rename
    inreplace "tools/qqem/CMakeLists.txt", 'set(EXECUTABLE "qqem")', 'set(EXECUTABLE "Qt Quick Effect Maker")'

    args = ["-DCMAKE_STAGING_PREFIX=#{prefix}"]
    args << "-DQT_NO_APPLE_SDK_AND_XCODE_CHECK=ON" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX, find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    return unless OS.mac?

    # Some config scripts will only find Qt in a "Frameworks" folder
    frameworks.install_symlink lib.glob("*.framework")

    bin.glob("*.app") do |app|
      libexec.install app
      (bin/"qqem").write_env_script libexec/app.basename/"Contents/MacOS"/app.stem, {}
    end
  end

  test do
    ENV["QT_QPA_PLATFORM"] = "minimal"
    assert_match "Qt Quick Effect Maker", shell_output("#{bin}/qqem --help")
  end
end
