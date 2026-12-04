class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.34.12.tar.gz"
  sha256 "9e1442b42170786c67a583fada4d6172361dceb4b4c5d4e09d8896915d4df5ff"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3567d40fdf254e4aa650e2090ea167d410a17afb18de68ad7cd926889042be28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3b4ed79eea4ef55de747cc5a54fb121a61c8caed798951d3f9445aa4a409b37"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca3866c45286ce9f07c3e151c3af1d93a36934c3f96e2d4a58ab8954dd1af729"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a4e97035b5388faf1efcaa78fac69563c7b36117a4e10f0b51092f84f0c991e2"
    sha256 cellar: :any,                 arm64_linux:       "9f10b506ed0307aee33138a9d581e528c4fba471982601433a4bfbd7b78ff47f"
    sha256 cellar: :any,                 x86_64_linux:      "891275617cbee4c1f0725d5c3a8488ccb2743bb1312177ed1490f31fab0026de"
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
