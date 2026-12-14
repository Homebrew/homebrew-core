class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.34.15.tar.gz"
  sha256 "daf37945c4a5302091b163d3662b5beef3db52933e16ca936e4a86fedbd1f08e"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e6743d31f4e86d40fb03a4c8eab94c2b0249f0b185cbbbc7a5d2e5f54edad60c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd1d892d662d9ce7c509f665b8cd41dba9d81e84f7d829a91181454ab923abe4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "301b549af94849b731c1eb63de2d8b6366c65b8c14455ee64b5ef53c0b50c7b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bfdc839630eadbf4ab508c868601046409e16008950133e57dd5055d1fbc6829"
    sha256 cellar: :any,                 arm64_linux:       "e42efb9e38c206eb32a12b5119c18a1d02593625d68de7743df344b2e46d580b"
    sha256 cellar: :any,                 x86_64_linux:      "6de752f6c221ec62b00af71f9c491d625a5193ce1d6c60340ef975811b8e8587"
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
