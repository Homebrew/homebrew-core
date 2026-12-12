class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.189.1.crate"
  sha256 "e0ab347cda7026ea1f837223834f66365eb06d5cce62437bebbb7ff48d68810d"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f9a0376243491508c060b62b46d404cf63398ae772358c469a6205c36d9e309a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1383efcf3253f735b8ad9176caf0f5cae1fe70786c91941f44bd82681202da21"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "811aa1c6ad1f4b3130a0a79b29dfa23223159fefde7f207121c8e21d252cbead"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db4a11c46326230578fdfa488bde3ff9420746dad58324e945a14198f35b778e"
    sha256 cellar: :any,                 arm64_linux:       "c9196d7f5076ba0c1a485d2080963a1ff39e1adf92aa9d7ddfd70b612b669901"
    sha256 cellar: :any,                 x86_64_linux:      "569c9124f2470ea1350ebcdb0c09396f74be8fe99c6888267965cf4ec8953901"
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
