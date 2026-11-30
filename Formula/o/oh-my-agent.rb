class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.0.1.tgz"
  sha256 "ff9f7bdce985c56cca08b4078dda123082d3ff02ec681eaf6f0cec7658c3dc27"
  license "MIT"

  bottle do
    manifest_sha256 "a7ab4b795f4f2b32131f5358524c78dfdbfec989d0eb0911c5a5c1faa3fd709f"
    sha256 cellar: :any, arm64_golden_gate: "6761871898a6b1640a82af6d450d85d68496551c5e32895915a9c3569fb47d14"
    sha256 cellar: :any, arm64_tahoe:       "aa366c3fa9f0861d2d85969b666f7594126d95cb8a28acf3122d68ff723cfa18"
    sha256 cellar: :any, arm64_sequoia:     "782d200a215714e50ca503c8770ece180a4f4791e0387a975b6915a48ba17752"
    sha256 cellar: :any, arm64_linux:       "b41493c1ba001bcddd61859e67690d9e6fa9287af5988f7641731fda32e7da53"
    sha256 cellar: :any, x86_64_linux:      "b198281883d184257353cf44d4f443c4c0418f188207f261b369b269f1c1a4ce"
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
