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
    manifest_sha256 "dd6b427e8e68a24b8b1805eb5ee8137d1c0f2881b7d2c39f3ced32188e4d3bf1"
    sha256 cellar: :any, arm64_golden_gate: "e9245cd0253496397b29a099a91a127b32d8d5abd504cc071112a1926d50137a"
    sha256 cellar: :any, arm64_tahoe:       "f460cd06cfa6d93262447ebabb63c97e972474e4a9fde4adc46b86386e826cd7"
    sha256 cellar: :any, arm64_sequoia:     "7c8e30296509c7429b88f1e0305a8a444a83334237f6c70ce06f990c13cc7fa7"
    sha256 cellar: :any, arm64_linux:       "76795e3d469918a87a636b398aee2f84326b2cf46cd460f57751ae0ec85f38a3"
    sha256 cellar: :any, x86_64_linux:      "2d3b1614ae9f8120d19e4bf70e52ea75d4e91920afa4e988495de84ff89eb2cf"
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
