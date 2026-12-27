class Rustscan < Formula
  desc "Modern Day Portscanner"
  homepage "https://github.com/bee-san/RustScan"
  url "https://github.com/bee-san/RustScan/archive/refs/tags/4.0.1.tar.gz"
  sha256 "cee8128152cbed0c342c1f8da650e6059d13499329e66031769a30a6be1215f6"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "92731176f6cfde469fb8b26c00064933ffeb934f1f5e1addfae264e38093be23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37bb961ac00526585e58d73e03ba8fba47bec1efd9a329596aa7ca7e2cddff5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6102692241635fb522243bd305d59db8dedbf7865d2b4a00455fdd763d8da67"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e09a0e3fe9270e0be0430eddd74db5f8904529a52579e2737af4194afccf8391"
    sha256 cellar: :any,                 arm64_linux:       "cbf7b5f8c7c6f4c5617a052a4b4804ff5482630416940d6fce12de336180c19a"
    sha256 cellar: :any,                 x86_64_linux:      "275e3b6cfad787dd82956d6c82981598eeca18de08032602c4949c23db1df7e8"
  end

  depends_on "rust" => :build
  depends_on "nmap"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    refute_match("panic", shell_output("#{bin}/rustscan --greppable -a 127.0.0.1"))
    refute_match("panic", shell_output("#{bin}/rustscan --greppable -a 0.0.0.0"))
  end
end
