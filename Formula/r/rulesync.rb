class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.18.0.tgz"
  sha256 "c90ef8318d7159fe2c8ede91a79e52f591988bf4505e612dbbd7981ea6f7d364"
  license "MIT"

  bottle do
    manifest_sha256 "b8990c226469c3b99ba4f3185f80dfcd90207479681d00d6a9786b0710ef358f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4cb7546492895159bb3135448611cd9fd25afa10b9ac1d9c7933220ab41a41a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4cb7546492895159bb3135448611cd9fd25afa10b9ac1d9c7933220ab41a41a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4cb7546492895159bb3135448611cd9fd25afa10b9ac1d9c7933220ab41a41a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a9044c2dec4d44fe01804bc13ebcdc8566d54989440a17c253712af115e7516e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a9044c2dec4d44fe01804bc13ebcdc8566d54989440a17c253712af115e7516e"
  end

  depends_on "node"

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
