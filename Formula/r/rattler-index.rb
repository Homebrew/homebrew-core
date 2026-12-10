class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.34.14.tar.gz"
  sha256 "38b6483b3e633aa4699d6748ce3531ed5ac3b9abe3f9d2e3f9ffb050e3d15fbc"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1850f6c8e6e8324b2de513dbf20a0391b13f86f9952a16e9644ab9dd129110bb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de61f05679da0f5ff25a95bcd83f1147417c5905baa0667f66eda2dfab2ad96a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e721dbf4fa2032f8a32169125aa22afe2d7716ef859dd562eb74f0a60e030b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe1fe365f95145e1a3884db0101ad330fd281fc3ad56a24379dbea3f0efefd41"
    sha256 cellar: :any,                 arm64_linux:       "7db0f6c3d201a2109c281d5301c960d5a889947cb168f33d4d335478610ba308"
    sha256 cellar: :any,                 x86_64_linux:      "0fa1e51e7769c91edc1fa39bcf28e4e691a401c16d2cc8682681f0edae117ac8"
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
