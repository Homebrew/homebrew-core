class Libfabric < Formula
  desc "OpenFabrics libfabric"
  homepage "https://ofiwg.github.io/libfabric/"
  url "https://github.com/ofiwg/libfabric/releases/download/v2.8.0/libfabric-2.8.0.tar.bz2"
  sha256 "5de7687d2d097bcb79b7520d34cf5ebc111aa4b36e37c4266cbbd73750f39951"
  license any_of: ["BSD-2-Clause", "GPL-2.0-only"]
  compatibility_version 1
  head "https://github.com/ofiwg/libfabric.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "10b64f9d8b9ab1f23841c9f0a7780846e6594556a7dde4cb1669b7c99b965e28"
    sha256 cellar: :any, arm64_golden_gate: "298dfff746483c5f82783f9f54c1eea419b1ba14b4c24015ccad1ef7354f3a5f"
    sha256 cellar: :any, arm64_tahoe:       "8d08ff7215f44f5a9c1a2ab8d3eb395adbef082e343621d35bc8e90087708144"
    sha256 cellar: :any, arm64_sequoia:     "a32d9a3c1123527531a2a996dd691a98e5698a14e36742fcb9e01278393a68e2"
    sha256 cellar: :any, arm64_linux:       "2a4ae6cb82d73471f6dd660315b75e2e63cf80876523e1bf5f362e620d44fb80"
    sha256 cellar: :any, x86_64_linux:      "4a0d662b57b8dc3142c19346ebf7e45f3c4f57e6465603391a1a618891e8626f"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool"  => :build

  on_macos do
    conflicts_with "mpich", because: "both install `fabric.h`"
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "provider: sockets", shell_output("#{bin}/fi_info")
  end
end
