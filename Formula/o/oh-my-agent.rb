class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.16.1.tgz"
  sha256 "71c3e697992545647a6e0205e1214e89031b14b2d5bd7fca5ca36ab6728d271b"
  license "MIT"

  bottle do
    manifest_sha256 "f0c50fd63dc65e12431463666fe4f9e924432dcefd682d607d52f8e8a036dd89"
    sha256 cellar: :any, arm64_golden_gate: "b7c44024502c550ab67fe0c5a03ea60790896faf870092085ed808a9d8a86662"
    sha256 cellar: :any, arm64_tahoe:       "33c17793c3e51cecebe13b3e4c49ea11013edd989cb70bc6b70833d97d5c01a4"
    sha256 cellar: :any, arm64_sequoia:     "23cbb553116126e7bf1b6cf4e541469686528d9e5d8d47352f1b526341d87d14"
    sha256 cellar: :any, arm64_linux:       "73abaac7153618ed4e9ee9ff8da4d8e14b1a4ef6acc82798071ed9392773576c"
    sha256 cellar: :any, x86_64_linux:      "e1b3363e06917a5dc748dc9128c10e6ae7f27ec9fef5343d5765cdbe4ef757cc"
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
