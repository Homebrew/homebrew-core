class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.192.4.crate"
  sha256 "8030b9fc402dde1c9becfce788a9fb0ba4e66ccbe295dfc705fbcfec84c4757f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "bf418617e0f37d8fb17d7ada53a2d67f75b734c04a09317cbc6aed50fde2ba15"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d1892fbd3b8841aa1e843767f93a3da7fde978ec2589ab54d75d6f6c88ad08aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b9aca7c4ac2850ac70e9f80ba2a4ed3714a9832605bf70cc9c9cad765c765d80"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "459c4d2cc2846b06ff6c1101a294358bdd5b64c43a1ab709bd3c192cb2ba70c9"
    sha256 cellar: :any,                 arm64_linux:       "460f26661e3b55cdf78bd172091a91316ef32c9b5529e3ef4d9c78962abe2ae8"
    sha256 cellar: :any,                 x86_64_linux:      "42d6ab4185d85acb05cf46460bb94134f5c185dfb1c77a110b7d156d811d9946"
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
