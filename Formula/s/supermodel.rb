class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261206-git-7411eef.tar.gz"
  version "0.4-20261206-git-7411eef"
  sha256 "16af85613ae15bbf726007900cf944ab1a6fa5f9f52467ad7416058ff6bb3480"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "31d46788265e54db5c6f6bf147dd4e67eb5a79b47b146e167308776439ba1ccd"
    sha256 cellar: :any, arm64_golden_gate: "f3ed0e7124baabe5e2eb0cd405c2d13aedf0a1b3535e4542b4fde1cfebe3d2cf"
    sha256 cellar: :any, arm64_tahoe:       "0a9f1c20a622f12c81abe0beb8cd20c5faaed87f8bbdc63639bfcf3117d082ff"
    sha256 cellar: :any, arm64_sequoia:     "1fa8639a1595e0c5c4dbd25afec665946b71556a97144205f130532af4510584"
    sha256 cellar: :any, arm64_linux:       "345319b92c0835eb7140f212e532a2aecee9782887a3c4c25859572db524472c"
    sha256 cellar: :any, x86_64_linux:      "f64a06cc1d92ef20d8bf3895820d80d8ef2e8f81766e442b81b5ffff8d558033"
  end

  depends_on "sdl2-compat"
  depends_on "sdl2_net"

  on_linux do
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Not using Makefile.OSX as it uses prebuilt frameworks
    system "make", "-f", "Makefiles/Makefile.UNIX", "BIN_DIR=#{bin}"
  end

  test do
    system bin/"supermodel", "-print-games"
  end
end
