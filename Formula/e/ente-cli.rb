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
    manifest_sha256 "ce52ef6ddb39eb260286349926243e547f691fe2d67cd605381c62b67cd22e55"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c515886570e0de9ef642d90fb2f22adc96084d4f02952fa3e42e2afd4878669"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e90b3d7b814ad43fb45d6c89b9bc1b83c5d686018f7bc26ec33d1dae188c054"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2e90b3d7b814ad43fb45d6c89b9bc1b83c5d686018f7bc26ec33d1dae188c054"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "2e90b3d7b814ad43fb45d6c89b9bc1b83c5d686018f7bc26ec33d1dae188c054"
    sha256 cellar: :any_skip_relocation, sonoma:            "0d9a6a8a180f866e6f98d36647ac1b0c0cb429a9fbf8e87cbb27afea110b3ed0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20f4389aa51580b8f1455b247e7bc6d7472e9ee5121a1ca2e7692ceffb517e92"
    sha256 cellar: :any,                 x86_64_linux:      "f8305eb32e5efc46b81c1993fdb5103802e9ef52352e16bb0d05dbe9f4204f38"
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
