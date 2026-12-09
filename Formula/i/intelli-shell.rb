class IntelliShell < Formula
  desc "Like IntelliSense, but for shells"
  homepage "https://lasantosr.github.io/intelli-shell/"
  url "https://github.com/lasantosr/intelli-shell/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "19ad491ed477dd072b23bbd971c58f5e469f2197df4617c37adb7d7521ed88e6"
  license "Apache-2.0"
  head "https://github.com/lasantosr/intelli-shell.git", branch: "main"

  bottle do
    manifest_sha256 "45c29fe86f5aba3a7e3a9254943c8c861c5e18796a8c6703d728425479800f02"
    sha256 cellar: :any, arm64_golden_gate: "c521fa26ed58c2a537cb22b5f997f6343c522a76d1657234f2ecaf707606bf8c"
    sha256 cellar: :any, arm64_tahoe:       "37890ba649f2abba074c7ec69297b8c29f18c68c77e6af05515962e37ee50f3f"
    sha256 cellar: :any, arm64_sequoia:     "7275c88fba890953d5b5887e7f22b10ab7af2b96a554ed419a6fc97289dbda2e"
    sha256 cellar: :any, arm64_linux:       "3cb6188e12d871efa82405d9399e6552d2840203fb9059d5368837c3c886ae64"
    sha256 cellar: :any, x86_64_linux:      "ff3932ff2f5081fab67b835135600c827790796c8193434d8aea5132c4d7d200"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/intelli-shell --version")

    system bin/"intelli-shell", "config", "--path"

    output = shell_output("#{bin}/intelli-shell export 2>&1", 1)
    assert_match "[Error] No commands or completions to export", output
  end
end
