class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.16.4.tgz"
  sha256 "88f4c012ea2071dafc85228e46fec18cf8ea453d02aa2496e42d46fb97244e54"
  license "MIT"

  bottle do
    manifest_sha256 "421808d6ff53ce0bdc1b63e4057a3ccd651cec8c7efd5028605f40f99d4842ab"
    sha256 cellar: :any, arm64_golden_gate: "ba171d9bf90fcf56051016e2f58ddf00e21a224cea21ea2a7a0189bf5e64812f"
    sha256 cellar: :any, arm64_tahoe:       "9dcb887ad263c4048d80d26f7098a228374dff3d7ac4cc4d636ca1381c372809"
    sha256 cellar: :any, arm64_sequoia:     "955acd09614c9a615c8ccf053dd4640dca1672bc7987b94196db649fed1fe75f"
    sha256 cellar: :any, arm64_linux:       "4d411cc2e2f5df371b0d04a30bdf899141b60ddf8f3feb001acb08a25a00be43"
    sha256 cellar: :any, x86_64_linux:      "c145e46634c5371ed5f658d58741754ddadb3f6567332305ce206088993415df"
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
