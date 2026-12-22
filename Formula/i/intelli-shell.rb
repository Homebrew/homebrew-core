class IntelliShell < Formula
  desc "Like IntelliSense, but for shells"
  homepage "https://lasantosr.github.io/intelli-shell/"
  url "https://github.com/lasantosr/intelli-shell/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "7dd9f8b1020fba3ba0ba65d97693b0c48246983ac47f607344b969e6878bfba5"
  license "Apache-2.0"
  head "https://github.com/lasantosr/intelli-shell.git", branch: "main"

  bottle do
    manifest_sha256 "ff28c1dd392b50e694cfb574de1b1dec86f3e373571f89eb23888552478a0ae0"
    sha256 cellar: :any, arm64_golden_gate: "702f7d86b59464d728dbe4cb7cf64e7ce66b7b799ed0a83e31ac2c5a7b4305be"
    sha256 cellar: :any, arm64_tahoe:       "576977fda25d1a58fcc4e3b5a4e319c7476320ba8ebbf402dd768c5fe22959f5"
    sha256 cellar: :any, arm64_sequoia:     "6300b05382aac414cda24904b6538f42c17a03554548294e9a813b23cdb31405"
    sha256 cellar: :any, arm64_linux:       "2d0330d4e237bb75e19f7bd2160287169d17d24f9ec82db1bc41533472159211"
    sha256 cellar: :any, x86_64_linux:      "8414817dd7edb1c61abdb1287222d800a89ffad6a12e03cb5c6845e462120f61"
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
