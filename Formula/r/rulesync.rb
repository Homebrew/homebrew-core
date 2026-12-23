class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-53.1.0.tgz"
  sha256 "1566e9a753cabe78da97cb952cf53a852248916817a195fd50c58a62fde7fc2e"
  license "MIT"

  bottle do
    manifest_sha256 "ed6845051737be68ec5e4d58f620f513eb73a28ea94b73af805cd26759702e12"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b29200d58f4679a5aa49558071293f6d0a15b6d1c63a3043d9bc9e91a739a0aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b29200d58f4679a5aa49558071293f6d0a15b6d1c63a3043d9bc9e91a739a0aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b29200d58f4679a5aa49558071293f6d0a15b6d1c63a3043d9bc9e91a739a0aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a8bc8deb4c67ff2f018a83c763cc4e1338842ef886bb59c87e3fcb360ede7b2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3a8bc8deb4c67ff2f018a83c763cc4e1338842ef886bb59c87e3fcb360ede7b2"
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
