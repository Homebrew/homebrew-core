class EnteCli < Formula
  desc "Utility for exporting data from Ente and decrypt the export from Ente Auth"
  homepage "https://ente.com/help/cli/"
  url "https://github.com/ente/ente/archive/refs/tags/ente-cli-v0.4.10.tar.gz"
  sha256 "7be01e713a2f7fae4359653f4803ca0af13616c5940aac5b84001cfcb63aab7e"
  license "AGPL-3.0-only"
  head "https://github.com/ente/ente.git", branch: "main"

  livecheck do
    url :stable
    regex(/^ente-cli-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7fef78552d3419dfbb8da48605949ba4657931453e557d99ce7702e0b1e554db"
    sha256 cellar: :any, arm64_golden_gate: "9e8403f0e7dd98c274632a8041feb39b5e1928353b27d1f871ef4a88c65cb199"
    sha256 cellar: :any, arm64_tahoe:       "fc3768337b87e0d8cdcc4fcd26d6bb5e1390b10a0c1f81901a6bdfdcfa401b99"
    sha256 cellar: :any, arm64_sequoia:     "0214b756714ebbd41ae6f7e6173ea8733f0992484f2d21e4bc29175c8cfa8a56"
    sha256 cellar: :any, arm64_linux:       "0003de85aa5fe64aff7ea4e8c3777cf003d4ddff573dead396f5d98fa4f0c121"
    sha256 cellar: :any, x86_64_linux:      "28945e347e3aadad9c875de5c9b4fb0af37be1f534dd40da7b472c314774d8d1"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "sqlcipher"

  on_linux do
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # Link our `sqlcipher` instead of building the copy bundled with `rusqlite`
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    cd "rust" do
      system "cargo", "install", *std_cargo_args(path: "apps/cli")
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ente --version")
    ENV["ENTE_CLI_HOME"] = testpath/"ente"
    ENV["ENTE_CLI_VAULT_KEY"] = shell_output("#{bin}/ente vault key generate").strip
    assert_equal [], JSON.parse(shell_output("#{bin}/ente account list --json"))
  end
end
