class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.36.0.tar.gz"
  sha256 "8cf95f53a83fd8d617f4946389170c5650981d837fc963f978b47879f1ca668c"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "083866e956cd9155da2e55cae8f49a32ce7483d0d9760e421dba97304c92f8cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "086e7af2b8658fecac5161e11778828ac10d359884f4ba368968eba5bf3f4bf0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cd2698ebda170af62ad4b1b82125035a355025c26f0fb89d3f4113a8bbb1a18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32433d6391a23e6829966167d734398b3f7fccdac59de7d882caa2ac156002e3"
    sha256 cellar: :any,                 arm64_linux:       "639f5c13615562ae48cc188c671411025eb134ea562c38a37e280857c3e9d3a3"
    sha256 cellar: :any,                 x86_64_linux:      "854121cb01bd76ba2a91f9e6d6dde513d308bb99a2e194d626f31dcccc390c3f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    features = %w[native-tls s3]
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "crates/rattler_index", features:)
  end

  test do
    assert_equal "rattler-index #{version}", shell_output("#{bin}/rattler-index --version").strip

    system bin/"rattler-index", "fs", "."
    assert_path_exists testpath/"noarch/repodata.json"
  end
end
