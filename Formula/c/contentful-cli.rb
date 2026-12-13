class ContentfulCli < Formula
  desc "Contentful command-line tools"
  homepage "https://github.com/contentful/contentful-cli"
  url "https://registry.npmjs.org/contentful-cli/-/contentful-cli-4.0.18.tgz"
  sha256 "8fb06e228a53b5370bd325cb31ab91e08e7cbacdc938cc607d539c530d1999e7"
  license "MIT"

  bottle do
    manifest_sha256 "af821d65cd8d8835749a86ff43f0bd590ae223bab12cd5e750962a10e84a304f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9596a45eb9a4d429e6a304459d30daa4a9fe8cc0f7c8fa1a58208515d745cae1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9596a45eb9a4d429e6a304459d30daa4a9fe8cc0f7c8fa1a58208515d745cae1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9596a45eb9a4d429e6a304459d30daa4a9fe8cc0f7c8fa1a58208515d745cae1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9596a45eb9a4d429e6a304459d30daa4a9fe8cc0f7c8fa1a58208515d745cae1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6dabd122a7980ebfd3290ec6ff10d32875d9b974307bc1c8f3c5bab5ff1b09f3"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    # The npm release is already transpiled; do not install its native build-only compiler.
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.fetch("dependencies").delete("typescript")
    (buildpath/"package.json").atomic_write(JSON.generate(package_json))

    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/contentful space list 2>&1", 1)
    assert_match "🚨  Error: You have to be logged in to do this.", output
    assert_match "You can log in via contentful login", output
    assert_match "Or provide a management token via --management-token argument", output
  end
end
