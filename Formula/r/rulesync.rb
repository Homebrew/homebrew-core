class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-53.0.0.tgz"
  sha256 "1d5476030a1e8d739f33590053c09eedcc8d51371a71c26190342461984a6711"
  license "MIT"

  bottle do
    manifest_sha256 "14f846a8d145cea10790555d24913bd640ec326cc1c609d9fd8d7e9ead08d091"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c47e9d163f4e611283d387cbacee7716f6b927a5fd188a1b79f67d5f59928cdd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c47e9d163f4e611283d387cbacee7716f6b927a5fd188a1b79f67d5f59928cdd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c47e9d163f4e611283d387cbacee7716f6b927a5fd188a1b79f67d5f59928cdd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54b8f1d7f009845fa19c4574b017d73cff424bba6b4ce0ae5f566e4c5523cfea"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "54b8f1d7f009845fa19c4574b017d73cff424bba6b4ce0ae5f566e4c5523cfea"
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
