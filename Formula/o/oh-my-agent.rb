class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.15.1.tgz"
  sha256 "b821edb1ee9e68fd49a6f20e315c7ff48ccee47c362b33ca5962d8f884f7067e"
  license "MIT"

  bottle do
    manifest_sha256 "9215328745edad69841829b1cc65cfe4c2b13dd9d9b17fec5e285bdfdcdea68e"
    sha256 cellar: :any, arm64_golden_gate: "29d5a5c70899544d4faf0320c8c7df98a1ccf52e863a8bc6ddec33c2f0fca65e"
    sha256 cellar: :any, arm64_tahoe:       "b007cb925fdf7084dc4adf70a23fa0891b6bc1d933832eee76582fd1b8d55a42"
    sha256 cellar: :any, arm64_sequoia:     "02a829c9eb05b51332e4af23f4d6a2393ac657d1790a77cbfd10f8ad08b70298"
    sha256 cellar: :any, arm64_linux:       "bdf00baaa578f0c114e9e173f8ba950cdcb55c7559e6fb4421f1d3640409a477"
    sha256 cellar: :any, x86_64_linux:      "bdd5ee1bfb87107e195cfe723ca1bb2173f45cfd36d544ed74d015d51ad849f1"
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
