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
    manifest_sha256 "a36d0c47daa9ff484ed36651c6884be1ff304a2eab85ce4a01a4bdb31fa6d209"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a7eeed96bda0e697f19fa18a192a6c620430d140a7f20b748da5494c60f8d26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9338e59331cf8c5634e535a3168cc344544e36167003d908b76e0b93332a9f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02d3c92905db94cdc7897cb66b44d6fd685b3fa1a3745c2b3abc7ecd50a57bf2"
    sha256 cellar: :any,                 arm64_linux:       "9e91e1b46dd049f065daa60ba3e8ca135bb1a062b52d6911e9483f16f07f46e0"
    sha256 cellar: :any,                 x86_64_linux:      "27a65ff1ae9bd6520cf0cb6be6a7542c77d8ed48636ca4cd1092286e83de556a"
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
