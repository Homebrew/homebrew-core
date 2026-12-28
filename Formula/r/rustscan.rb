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
    manifest_sha256 "40e64de6fcb91417ba6bd2ee29c8171d6b10dddf7da1d1b0240adaeaa61f7af8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38a953d58e70f866b4342ad56f5fcd3b82937f51123d01e7a385591d96ed451b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "143d9160ef7ec350772d03bec070a2bc59838484b0aa621867c082fe9040e04c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "963c4faced555a4a5fd42d147aaea440767f1b5e076381b5edc6362e7251f9b4"
    sha256 cellar: :any,                 arm64_linux:       "8e6717d47066e58ce280d2b6ee2365d43860a33b336a5222ce204f66ea3e0c1c"
    sha256 cellar: :any,                 x86_64_linux:      "1dcd29ab61fecd044dde95c7c4e2a8884c72dc76d0f2fa6ad26a79c3450d2a40"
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
