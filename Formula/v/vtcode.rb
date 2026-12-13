class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.190.0.crate"
  sha256 "6584b785f0bdfa909ef5600fb9882153a00c792d01caeefb3dc38536a29162f0"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "df052e51a96aacc74d5117e48421d39c2bb6e8610be8177cf070bc4380ea6fc0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "78dd5d6b43e3797cc795cb68bf8960e64e8794c8c7c50f0baedc85cbcb1c9f7a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82f8ef34e6382dc5ca152961e7299012322113b66ff01a1a7a15f43716a5f794"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "188b0e07f6c8f43f4d4a3255936553dddb5e5c3c00ac9d2e599b636101ed9851"
    sha256 cellar: :any,                 arm64_linux:       "c7ba5cd48d1d30239cfa72da22c63012958c6a418deff1dc78d192543cdc4e40"
    sha256 cellar: :any,                 x86_64_linux:      "735c95f9cd8b0be9f0ca2384c2ab48446041ed40bccab67a365f54d480c17498"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "ripgrep"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vtcode --version")

    ENV["OPENAI_API_KEY"] = "test"
    output = shell_output("#{bin}/vtcode models list --provider openai")
    assert_match "OPENAI", output
  end
end
