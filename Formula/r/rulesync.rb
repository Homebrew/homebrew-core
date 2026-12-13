class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-47.0.0.tgz"
  sha256 "e7ce669b0bd2aa2637fe1f3ff7b5215b4b742bc7868bc6a8b9a1cfc177c7eaa7"
  license "MIT"

  bottle do
    manifest_sha256 "6776bbb99c1fa2e22547468f002169114a1bb29eccf24e39925bc60bd399ac42"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7e8374bc4f2bb2bc563a91d919b8c8f6ef65953ecb795f75b8b6f1c388bbc12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7e8374bc4f2bb2bc563a91d919b8c8f6ef65953ecb795f75b8b6f1c388bbc12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c7e8374bc4f2bb2bc563a91d919b8c8f6ef65953ecb795f75b8b6f1c388bbc12"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3bf560ddb01795e7cdeed4a00c2ad5bcdf7e539a4aade3b2da99c5971a3080c5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3bf560ddb01795e7cdeed4a00c2ad5bcdf7e539a4aade3b2da99c5971a3080c5"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rulesync --version")

    output = shell_output("#{bin}/rulesync init")
    assert_match "rulesync initialized successfully", output
    assert_match "Project overview and general development guidelines", (testpath/".rulesync/rules/overview.md").read
  end
end
