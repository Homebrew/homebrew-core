class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-54.0.0.tgz"
  sha256 "d1215dcb71d3966a5a1116887b7e7faaa3f26fd94e65f4a61ada74c7a6bfddbd"
  license "MIT"

  bottle do
    manifest_sha256 "196682dd749ae493530ae35308410be72e642a5f20aaabc10726a8c31328f77c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dadc94b05d930018aba429787c3d4187bb409766170f45e428ff01cda2b99057"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dadc94b05d930018aba429787c3d4187bb409766170f45e428ff01cda2b99057"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dadc94b05d930018aba429787c3d4187bb409766170f45e428ff01cda2b99057"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "081cc7b15940a6bacd5a1c8e091e0b9f75c0f85180c50ae77c10df945ad8e256"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "081cc7b15940a6bacd5a1c8e091e0b9f75c0f85180c50ae77c10df945ad8e256"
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
