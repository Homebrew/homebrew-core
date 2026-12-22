class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.10.0.tgz"
  sha256 "a35b115fcf25efa39a7f6af1f420aa6a0a6fafd0ab906d3a821197eb812b5688"
  license "MIT"

  bottle do
    manifest_sha256 "55dc3695179677d5285ec3eab37d8580ff2675a80e2ca31dd67e2bf04e5cc3a3"
    sha256 cellar: :any, arm64_golden_gate: "7119d1bc187992efec04ca41c24282d2766bb313b49a433567765d2246e4d5de"
    sha256 cellar: :any, arm64_tahoe:       "761b6c2a0a0e7a7c4a69cea3564d8f776f71b8df75627dd3571ac3e3a017c375"
    sha256 cellar: :any, arm64_sequoia:     "f9c1e009bbcaec088aadf10db6da901179c5bc7abb59087e17882c1b0915dc8e"
    sha256 cellar: :any, arm64_linux:       "d3d45fccf8f07fd88e1a22c0a598b4d6b49724e4f99f1297d8845ae0dac65db2"
    sha256 cellar: :any, x86_64_linux:      "2277f5218f029bbf318b33ff7a8151ce185058a3b3dd3a33fdfac46538778132"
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
