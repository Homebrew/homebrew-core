class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-48.0.0.tgz"
  sha256 "8be57c325b9eb6123910397c5c2b8c950810c0f3e8c84cfc115efcd3f4cd0886"
  license "MIT"

  bottle do
    manifest_sha256 "86ce493f0b5e2e0febf4d855f4b49dfba015de8935dfacf42dd81748ab7873a3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa9a70e58160e6feadab034d2b7f47ee88dd92e56b574054497d758f331a50fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa9a70e58160e6feadab034d2b7f47ee88dd92e56b574054497d758f331a50fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa9a70e58160e6feadab034d2b7f47ee88dd92e56b574054497d758f331a50fc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "72a91258994537d2fb5355e9ce7728c76de571b66a234f3cde17408d577deeee"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "72a91258994537d2fb5355e9ce7728c76de571b66a234f3cde17408d577deeee"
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
