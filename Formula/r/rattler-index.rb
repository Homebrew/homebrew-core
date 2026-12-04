class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.34.11.tar.gz"
  sha256 "c1640e6dc9c996d4d07cfaebf94ee584e616bafd8ae4270fa602da68ec6e1c56"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "016938766ac78017ffb5fe3d9481eafeeb8336e831cee9883f8cf49a64484ddb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8263700fd6da982bb81e2351518a25f7cbdc417d2ab389971f5ed95da6577223"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecf26e104fddaea43eb3823f73958ab876d567b6e6d139763a18d441e079580a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7b934051862b871e390fb1c48ec4eb681f24209fbe7ba991904ee387989f765"
    sha256 cellar: :any,                 arm64_linux:       "cbc08dd486c6681f5931c11b5a1e858311e0b453ea4da8fc30226064dc1d85d1"
    sha256 cellar: :any,                 x86_64_linux:      "42fdd8955670db3a8aa56201b307d9db07cb33dee5fbb021ec3697a2ac56650b"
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
