class RattlerIndex < Formula
  desc "Index conda channels using rattler"
  homepage "https://github.com/conda/rattler"
  url "https://github.com/conda/rattler/archive/refs/tags/rattler_index-v0.34.10.tar.gz"
  sha256 "38804f9c7b9fe129cc828df269be48f8e3a5cd14f84803edbbd7d0c633a7b507"
  license "BSD-3-Clause"
  head "https://github.com/conda/rattler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^rattler_index-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bbc84d2ebfe6f343b0d479e3deed235c30ebdaebc5427da0c2c5f32762ebd40a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b58b914cfb5f4a97717955ee75fbba04e7d84e164a7e47d536d8d7bbae50f50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a42869a5fb0f44a40bc6d9475bdfd3dc86cf3a7cbbc392afa26523de3d9abf6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "43fd4bec93a05a1e9d579875540814097ad83e933f05962b707a0a2a8e7cfd0a"
    sha256 cellar: :any,                 arm64_linux:       "f561220fb9d3667434905e57db644d21f37371f351d61c5359aa727d62218d55"
    sha256 cellar: :any,                 x86_64_linux:      "7a1950b7720166bf7050c983aa1ef7f9466f4fc11d77f52af46c96ee482a9b7c"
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
