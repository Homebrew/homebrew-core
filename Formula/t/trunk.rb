class Trunk < Formula
  desc "Build, bundle & ship your Rust WASM application to the web"
  homepage "https://trunk-rs.github.io/trunk"
  url "https://github.com/trunk-rs/trunk/archive/refs/tags/v0.22.3.tar.gz"
  sha256 "fc9a56d3c000b45ca961905a7ac51f0207784ac1df5d801b4cf7c48c9c9e1440"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/trunk-rs/trunk.git", branch: "main"

  bottle do
    manifest_sha256 "4528b73a0276c7eb15f361fe903cc809eb0959bc4f349789a54e6486c8706f15"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f231c0afa76214df1f0cf805e87388dc164815b289f081ea6df23549414e48b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "857835b2b26d24aad1067960e3fc0b9c10bafb0528a3de1b5c141fcee827298a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "07abcc581384122a8a7fb53b3adfb268010959cf195e3f3cac683a6c4fea1095"
    sha256 cellar: :any,                 arm64_linux:       "e899fe1b8ae51d40b6995116a807edf421b3fd46aa642b08b8b02018c1596e7f"
    sha256 cellar: :any,                 x86_64_linux:      "1aa1e9bc9ca927e731c550ac1e276d5792f007ba6bd78f22c5161ccf9e0d21b8"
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
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    # For features, we disable update_check and replace rustls with native-tls
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "native-tls")
  end

  test do
    ENV["TRUNK_CONFIG"] = testpath/"Trunk.toml"
    (testpath/"Trunk.toml").write <<~TOML
      trunk-version = ">=0.19.0"

      [build]
      target = "index.html"
      dist = "dist"
    TOML

    assert_match "Configuration {\n", shell_output("#{bin}/trunk config show")

    assert_match version.to_s, shell_output("#{bin}/trunk --version")
  end
end
