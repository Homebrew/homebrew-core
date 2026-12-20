class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-52.0.0.tgz"
  sha256 "2f4392868a568b68abc651f65f7f85b62f85d6442a0ad78916ca812508b01108"
  license "MIT"

  bottle do
    manifest_sha256 "e6a638b68e49217ecf467403121157d0e2173fbd80b61a255d20a58671c66008"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0bff701811a13b58d651d5f72040c0a9b7abde473f9a4b44bc96df37e24444aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0bff701811a13b58d651d5f72040c0a9b7abde473f9a4b44bc96df37e24444aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0bff701811a13b58d651d5f72040c0a9b7abde473f9a4b44bc96df37e24444aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7520105d7af7141a873eeb5d31aa49052b08fec8e7bd6b0419bb4335b700e55f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7520105d7af7141a873eeb5d31aa49052b08fec8e7bd6b0419bb4335b700e55f"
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
