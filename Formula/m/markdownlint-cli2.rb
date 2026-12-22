class MarkdownlintCli2 < Formula
  desc "Fast, flexible, config-based cli for linting Markdown/CommonMark files"
  homepage "https://github.com/DavidAnson/markdownlint-cli2"
  url "https://registry.npmjs.org/markdownlint-cli2/-/markdownlint-cli2-0.25.0.tgz"
  sha256 "285bb72b80822f3e15b62b4e30508b92b881105577ea2a4ecad6d6cbf9f53bd9"
  license "MIT"

  bottle do
    manifest_sha256 "fccb39c6fb6ff13b92dc37538b22fcc37a22e7d44c42b670ced2f9e862cbb25e"
    sha256 cellar: :any_skip_relocation, all: "9a856d4f59a3284e7150221d3a48afa99d69259a2726aaf092317b58d17a1272"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"test-bad.md").write <<~MARKDOWN
      # Header 1
      body
    MARKDOWN
    (testpath/"test-good.md").write <<~MARKDOWN
      # Header 1

      body
    MARKDOWN
    assert_match "Summary: 1 issue",
      shell_output("#{bin}/markdownlint-cli2 :#{testpath}/test-bad.md 2>&1", 1)
    assert_match "Summary: 0 issue",
      shell_output("#{bin}/markdownlint-cli2 :#{testpath}/test-good.md")
  end
end
