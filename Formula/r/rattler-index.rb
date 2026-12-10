class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.34.13.tar.gz"
  sha256 "f1d5ecd5976f291ef2a1c4ad7d2f2ef707451e2f03b9354a129a0a971557403f"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2c4f7c49e17d36a8d73214e5ac8ba16bc5d9dda07581c910e25386e32fabb47f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "957b107cd3c8f55bd65c59598cd83fd9a4ea03ed6cf77df9b2f772b1c62c94ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c89401ab945c672606714d3450a5ab0a67ca50824c2027aa86e213bda0e0d5fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f9ae86e795ecd0b63dc47867a9cfd882c876ce7bbaed0d3fdc52f6860410586c"
    sha256 cellar: :any,                 arm64_linux:       "5f0a249e44aac4f2337eec6acefd1f36a7ce57b4f7a8e36be30a3dd5ab7ecb58"
    sha256 cellar: :any,                 x86_64_linux:      "c7cbd31377ff38bb47a5844259b8f6abf04d6fe574f8d43c430c2d529d5fb342"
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
