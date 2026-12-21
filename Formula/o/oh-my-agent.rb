class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.8.0.tgz"
  sha256 "a110bb60f72c10f7c94f7eb6199be646b4365959c431541bee022f4b0fb629ae"
  license "MIT"

  bottle do
    manifest_sha256 "596d694206040ca51a6d63c564843831c485057cc7f963903b798c0520ed316f"
    sha256 cellar: :any, arm64_golden_gate: "07e833bb20041419ff08ee4e9031cc256e34f1656267aae55becaca7fd52b160"
    sha256 cellar: :any, arm64_tahoe:       "c720cd039997486d4a175e15fcc8985b7d4cb082ddc2bc6ba6757556cf62d5d1"
    sha256 cellar: :any, arm64_sequoia:     "4c3cdb6c3342f0e0a19f2b06f843c506edf76aa6cc1ba30a5b42234ec6e51361"
    sha256 cellar: :any, arm64_linux:       "ec573c84948d4dd24e7ecf92c10b498a0cd3b70f93079cac0f454a6d383617e7"
    sha256 cellar: :any, x86_64_linux:      "36f6cac74b721022e5c7f156efcb529fd938c31b27486fd8bcfa097c2c5afcba"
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
