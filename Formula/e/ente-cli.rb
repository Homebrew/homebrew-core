class EnteCli < Formula
  desc "Utility for exporting data from Ente and decrypt the export from Ente Auth"
  homepage "https://ente.com/help/cli/"
  url "https://github.com/ente/ente/archive/refs/tags/ente-cli-v0.4.7.tar.gz"
  sha256 "4da3cae5b1625f3d44af4acf31fdd6611e6c0613dee99712ab91094231a4994a"
  license "AGPL-3.0-only"
  head "https://github.com/ente/ente.git", branch: "main"

  livecheck do
    url :stable
    regex(/^ente-cli-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "71ce92b275e27e16c8630703505fdb69500c0ed1cf573089782735e8f1be7072"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4e6d59d49ad9d08bfde629afa51ac4c8a8635e708e0d02c158e9dff0505ebf1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f518cb51625a5662448b868f754e7fbe0367ccf5180c0e3d839993e4c61b3273"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ab4292e6e133dbf52cefad471e09e311bcd16872b58cbb7d1b67e291bf0aff0"
    sha256 cellar: :any,                 arm64_linux:       "154582c1882c96ea47c0f679a448a0ba494e79c7def3bcadf05203596fa37691"
    sha256 cellar: :any,                 x86_64_linux:      "1666fb040df642297617bb8fc221835803299148097016c9161b0d9d1c29456a"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "rust/apps/cli/Cargo.toml"
  end

  def install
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
