class EnteCli < Formula
  desc "Utility for exporting data from Ente and decrypt the export from Ente Auth"
  homepage "https://ente.com/help/cli/"
  url "https://github.com/ente/ente/archive/refs/tags/ente-cli-v0.4.8.tar.gz"
  sha256 "994a0db20aa2f124e32e05644c8868b543c559031d14b653447fdb2c37597f95"
  license "AGPL-3.0-only"
  head "https://github.com/ente/ente.git", branch: "main"

  livecheck do
    url :stable
    regex(/^ente-cli-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a87cd40fea4412a306190f148d9cb2f9bce7af1fd5e950f5ba2136544ceb8b9f"
    sha256 cellar: :any, arm64_golden_gate: "3eade1dd0f98ee0b710182239d7eeca090e245ce0e93f37f4e2a7592da85196b"
    sha256 cellar: :any, arm64_tahoe:       "39c36ad7acea0d92b9b73f39b0322100ec237f1a00eea2178c9804be224fd267"
    sha256 cellar: :any, arm64_sequoia:     "40c96fb0dd03942ba0b7498289f4c9dbadbf8eaf5ebab87e85d041a7c66724c6"
    sha256 cellar: :any, arm64_linux:       "d03de90dec9279b19697eda80367d16e7eba8c30dba905b74928c151de36e314"
    sha256 cellar: :any, x86_64_linux:      "50ae2a79985496f3a7f729d275761128523591427b2c39c92f94c99c88f67403"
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
