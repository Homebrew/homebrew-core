class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.2.0.tgz"
  sha256 "61d49d2a43d514837cc8dfd579bce4f17b90eb2b701a7fc316ccb9324dae637e"
  license "MIT"

  bottle do
    manifest_sha256 "75a918ae70fe8b98f061e51683ab931bf5289b045281bf24cebf070e5927a8e0"
    sha256 cellar: :any, arm64_golden_gate: "95e91a2cba87d8d884aa15138c65a0518641ec743e8e9a0e653177cb07e5ceca"
    sha256 cellar: :any, arm64_tahoe:       "11cb9b6d190bf84e4cfe44b91b82b0b8ab49f85a0f5dc786dfd6ee3fd3817640"
    sha256 cellar: :any, arm64_sequoia:     "28f2aa2c4401bf03b543b12dbc4e9a7ecd96f4212b781060cc7c05ded9fc9457"
    sha256 cellar: :any, arm64_linux:       "01712667fe53069860a6f26648504062a7f71dea4cd0cf8c967577b07c99a782"
    sha256 cellar: :any, x86_64_linux:      "1707839b2b2c94c7e4589434ffa7fc5a0b3097ece7296e9c1ae55c15a22026a3"
  end

  depends_on "node"

  allow_network_access! :build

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
