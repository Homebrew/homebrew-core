class CalmCli < Formula
  desc "CLI allows you to interact with the Common Architecture Language Model (CALM)"
  homepage "https://github.com/finos/architecture-as-code/tree/main/cli"
  url "https://registry.npmjs.org/@finos/calm-cli/-/calm-cli-1.74.4.tgz"
  sha256 "59c9e94965675cb716db20f964519f0feac751db64534714822efd8f14a78488"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8375543014e1281684a83563000c58054596714d1002c6389dcba7e72e9ec7ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b3a884f9120ff83b65b28d95eb1a79b0672bbe14da5c6a45b18935cce86de319"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b3a884f9120ff83b65b28d95eb1a79b0672bbe14da5c6a45b18935cce86de319"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b3a884f9120ff83b65b28d95eb1a79b0672bbe14da5c6a45b18935cce86de319"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c18f80bc2f042879421ae169581eb839ea02a63053479a718113d6d7023bf5c3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f4e5b37514c78b652d77a245775285103a66b22f1318262e3ef91651866ddf75"
  end

  depends_on "node"

  resource "homebrew-testdata", :test do
    url "https://raw.githubusercontent.com/finos/architecture-as-code/717350bec736a7f931c7c09df6b0b0b56e51612f/calm/getting-started/conference-signup.pattern.json"
    sha256 "26bb2979bb3e8a3a8eea2dfe0bd19aaa374770be61ee42c509c773c2fcc6c063"
  end

  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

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
