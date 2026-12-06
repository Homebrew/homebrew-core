class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.4.1.tgz"
  sha256 "ae1d464d9ceee08de7a101ab9f68aa03d05a255902bae2a4d8545d88cf947619"
  license "MIT"

  bottle do
    manifest_sha256 "9b298c7bb941fff682f234c23f897388cf90a7525d6118e9055b627ea9959b29"
    sha256 cellar: :any, arm64_golden_gate: "ce50d54cade77580b8734af247f7d5169e21110c265a796d06748e89106f6160"
    sha256 cellar: :any, arm64_tahoe:       "4ac5cd71b5ce7e2ee0551609c51585992af44e58bbe5ea86eca858897f33993a"
    sha256 cellar: :any, arm64_sequoia:     "8296e7d981e475b0e4940c5269de014c9fcbd949ee3296b99350afc8f738c73f"
    sha256 cellar: :any, arm64_linux:       "5e71d97995fb6087b4966cf93dabce7b05fdfd82b47baa902b13fb79cf2c1af3"
    sha256 cellar: :any, x86_64_linux:      "a23a3360d636df9b802791624058fa04df40d3ce7ca78fcdc9b4b6b8afa11af3"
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
