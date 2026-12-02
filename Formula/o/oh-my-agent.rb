class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.0.6.tgz"
  sha256 "d4d373c35a271243a283cbe970654bfe4e8ae862ecd7064e109dd833ac97247c"
  license "MIT"

  bottle do
    manifest_sha256 "035104bae910c7a9039b872d896fa2261e4729e68a56ccc20ed3e30eb36f3dde"
    sha256 cellar: :any, arm64_golden_gate: "0c2f3a7e548898b2276cd7319de896522f2829d84aecba153ae904240425816a"
    sha256 cellar: :any, arm64_tahoe:       "df4a2639c28e61cb9603e2c7d72eb1a71951f4ccdf182ee41782811e1048677b"
    sha256 cellar: :any, arm64_sequoia:     "18fc7be99eb19dbfec4e4c7b1563789899c23dafedb32a3ece4d058f9ccc7693"
    sha256 cellar: :any, arm64_linux:       "5b9ee9f637acca1e4183977c57bd66c1ce3bdb3d45cba18946f7cfb5930ef7f4"
    sha256 cellar: :any, x86_64_linux:      "9dbd8166a3f22f4c318aec29b42071ca48eaf0a032caa4098f7fbe3f8eae449a"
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
