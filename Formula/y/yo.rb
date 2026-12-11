class Yo < Formula
  desc "CLI tool for running Yeoman generators"
  homepage "https://yeoman.io"
  url "https://registry.npmjs.org/yo/-/yo-8.1.0.tgz"
  sha256 "29c3a1b47239211af94870fe51422d7f854e478a168476991371b6e2e89883e2"
  license "BSD-2-Clause"
  head "https://github.com/yeoman/yo.git", branch: "main"

  bottle do
    manifest_sha256 "ee68f8bbc73e5d42bc661f84cab520d3967ebfc3ae1886ddbdeb7be781dead96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "078a144500fe8481e94d790bb0ca156210fb58fe051b7bf8642907b6d6b34e9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "078a144500fe8481e94d790bb0ca156210fb58fe051b7bf8642907b6d6b34e9a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "078a144500fe8481e94d790bb0ca156210fb58fe051b7bf8642907b6d6b34e9a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "70a2057046aa65463fa3f3014b4aac4125a3fc496b142968b62965c9c46ae832"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "70a2057046aa65463fa3f3014b4aac4125a3fc496b142968b62965c9c46ae832"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yo --version")
    assert_match "Couldn't find any generators", shell_output("#{bin}/yo --generators")
    assert_match "Running sanity checks on your system", shell_output("#{bin}/yo doctor")
  end
end
