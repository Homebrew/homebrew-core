class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.0.6.tgz"
  sha256 "d4d373c35a271243a283cbe970654bfe4e8ae862ecd7064e109dd833ac97247c"
  license "MIT"

  bottle do
    manifest_sha256 "4acfca9f74d8a0cbef28d541ad516769126190c3b2c439a4cfc19154f470447b"
    sha256 cellar: :any, arm64_golden_gate: "48d8d5755f515d943f7a1351b0ce4cd1411080f0d19dce4acb9e64bbf9c4433a"
    sha256 cellar: :any, arm64_tahoe:       "34271afa1628c46cf1b6f42f566e927e813a707e400594ae971e24567b56180b"
    sha256 cellar: :any, arm64_sequoia:     "921112336ca1321bbdc7502159e72adf2bbe9b59df28f24732cbe7131a241978"
    sha256 cellar: :any, arm64_linux:       "446e87800a38bb43964d03a1bf59c32f31ebb68cd8225454064aa6f34b1ca10c"
    sha256 cellar: :any, x86_64_linux:      "c33752831d19ea8988e488bf102d5bda3135bef72aa592e88fd153a8b118c9c0"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args

    node_modules = libexec/"lib/node_modules/oh-my-agent/node_modules"
    # Remove incompatible pre-built `bare-fs`/`bare-os`/`bare-path`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-fs,bare-os,bare-path,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    rm_r(node_modules.glob("better-sqlite3/prebuilds/*"))
    cd(node_modules/"better-sqlite3") { system "npm", "run", "build-release" }

    bin.install_symlink Dir[libexec/"bin/*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oh-my-agent --version")

    output = JSON.parse(shell_output("#{bin}/oh-my-agent memory init --json"))
    assert_empty output["updated"]
    assert_path_exists testpath/".agents/state/memories/orchestrator-session.md"
    assert_path_exists testpath/".agents/state/memories/task-board.md"
  end
end
