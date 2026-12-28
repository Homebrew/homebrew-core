class Verovio < Formula
  desc "Command-line MEI music notation engraver"
  homepage "https://www.verovio.org"
  url "https://github.com/rism-digital/verovio/archive/refs/tags/version-6.5.0.tar.gz"
  sha256 "bdeb6ae5cfecf64c3989eb81563fde8b51e873879151a093b7d9a5fc558aa373"
  license "LGPL-3.0-only"
  head "https://github.com/rism-digital/verovio.git", branch: "develop"

  bottle do
    manifest_sha256 "4b4fe425097ea40153ef29776f9b947426cb86a43a3817cf411335e559414921"
    sha256 arm64_golden_gate: "b10cfba5816c2c6950027ec393bdcf30c99f3af47f605904138d0f0ba125f496"
    sha256 arm64_tahoe:       "a791274caefe8114abd2eab4cba278db4ee711b8593d91861d94dd042a6a7d8b"
    sha256 arm64_sequoia:     "625368c14fa8790e6de9038713e3af19089856228380d9e4ed77dbb325e6e601"
    sha256 arm64_linux:       "31d1bde1075fcedb2f9ee2ca305c76c61194bd4921202192e17042b24aaf59a4"
    sha256 x86_64_linux:      "057b859e7e955369de32f309aeee2a6eb2b0f0ae5d88a4b06e9e2bd2096ee0ab"
  end

  depends_on "cmake" => :build

  on_sequoia :or_older do
    depends_on "llvm"

    fails_with :clang do
      cause "floating-point `std::from_chars` requires macOS 26 libc++"
    end
  end

  fails_with :gcc do
    version "13"
    cause "Requires C++23 consteval propagation (P2564) for `std::format_string` in `std::map`"
  end

  resource "homebrew-testdata", :test do
    url "https://www.verovio.org/examples/downloads/Ahle_Jesu_meines_Herzens_Freud.mei"
    sha256 "79e6e062f7f0300e8f0f4364c4661835a0baffc3c1468504a555a5b3f9777cc9"
  end

  allow_network_access! :test

  def install
    if OS.mac? && MacOS.version <= :sequoia
      # Link LLVM's libc++ as the system one lacks floating-point `std::from_chars` before macOS 26
      ENV.prepend_path "HOMEBREW_LIBRARY_PATHS", formula_opt_lib("llvm")/"c++"
      ENV.append_to_cflags "-D_LIBCPP_DISABLE_AVAILABILITY"
    end

    system "cmake", "-S", "./cmake", "-B", "tools", *std_cmake_args
    system "cmake", "--build", "tools"
    system "cmake", "--install", "tools"
  end

  test do
    system bin/"verovio", "--version"
    resource("homebrew-testdata").stage do
      shell_output("#{bin}/verovio Ahle_Jesu_meines_Herzens_Freud.mei -o #{testpath}/output.svg")
    end
    assert_path_exists testpath/"output.svg"
  end
end
