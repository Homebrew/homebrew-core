class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.189.0.crate"
  sha256 "eba9beed6c638fe2948a8085bf8866f092a88284e3bf5636572d750907636be2"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d2f6dffe7da3aba3a728705aab3279fb1986dcd13094bd6183e904344d860e6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e5febb5c3074a4764c609060b56d1476df1df95c761c7326d51ee0185176792"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eaaa7ebf891a40fd2fc71b5ae13bafabff939aa8fedf2f73a3be3ee073d553fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9dc6e5dbad4626c4e336652cf9e2e8686cfe7bc54afbb196ba39e8f9e7c5167d"
    sha256 cellar: :any,                 arm64_linux:       "ad307aa68cab0efb4f24a235d4815ea62801f41e3ebeaf7c12ffad836e16bcf8"
    sha256 cellar: :any,                 x86_64_linux:      "cdbae6e0c14962911bfb2eee29026ade26d730ea7f93427dc1f2b2f0fdaa8ea6"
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
