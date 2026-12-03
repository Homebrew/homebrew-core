class CalmCli < Formula
  desc "CLI allows you to interact with the Common Architecture Language Model (CALM)"
  homepage "https://github.com/finos/architecture-as-code/tree/main/cli"
  url "https://registry.npmjs.org/@finos/calm-cli/-/calm-cli-1.74.4.tgz"
  sha256 "59c9e94965675cb716db20f964519f0feac751db64534714822efd8f14a78488"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "56c7041e10fb63dad0ebd21b1bb3882c660d52ef714900ae0b98bcb962b81cc0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "80bd9dab804e0afd12d9c0222917a6b628c2a8a8dcf5ba07ea1b708de063e713"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "80bd9dab804e0afd12d9c0222917a6b628c2a8a8dcf5ba07ea1b708de063e713"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80bd9dab804e0afd12d9c0222917a6b628c2a8a8dcf5ba07ea1b708de063e713"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "020061e38a0fdcea62450a9656fac135c7c4fb71127352724012bdef32b41a78"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1e211c93995e29d7030501c21fd2e12de831934d27d7023c0630af473d13d6e5"
  end

  depends_on "node"

  resource "homebrew-testdata", :test do
    url "https://raw.githubusercontent.com/finos/architecture-as-code/717350bec736a7f931c7c09df6b0b0b56e51612f/calm/getting-started/conference-signup.pattern.json"
    sha256 "26bb2979bb3e8a3a8eea2dfe0bd19aaa374770be61ee42c509c773c2fcc6c063"
  end

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    testpath.install resource("homebrew-testdata")
    system bin/"calm", "generate",
                       "--pattern", "./conference-signup.pattern.json",
                       "--output", "./conference-signup.arch.json"
    assert_match "conference-website", (testpath/"conference-signup.arch.json").read
    # TODO: restore `--architecture` roundtrip once upstream `generate` emits the `control-id` required since 1.50.0
    system bin/"calm", "validate",
                       "--pattern", "./conference-signup.pattern.json",
                       # "--architecture", "./conference-signup.arch.json",
                       "--output", "./conference-signup.validate.json"

    assert_match version.to_s, shell_output("#{bin}/calm --version")
  end
end
