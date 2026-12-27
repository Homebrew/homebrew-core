class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.10.0.tgz"
  sha256 "1789e3026fa60b9bbb961bea9df8e079d645a3f4898b3aaab7dd78b731af5ebf"
  license "MIT"

  bottle do
    manifest_sha256 "d52c620372b8cdf2d356c0ad380f3b0edbd55f5e17caad9b85b83ff85377243e"
    sha256 cellar: :any, arm64_golden_gate: "5848752a9ba31a21c9ae75584d55afa84be6a70f61f4e3973fd1b99ac24954d8"
    sha256 cellar: :any, arm64_tahoe:       "e370a5060c0f1302dbd1ebde44e722d5cd77da804828f1921aba93c07901e476"
    sha256 cellar: :any, arm64_sequoia:     "e97b945e2055fa3d3f75b0e4d08f85239b6d34178765088276658b7b8f019655"
    sha256 cellar: :any, arm64_linux:       "93abec0097549ea52bfce576aa09f80672d35fe5c055736ebe55f47a08520ed2"
    sha256 cellar: :any, x86_64_linux:      "5c254919a2b007b4fef1fa9d994e5dde8618f81d76daa4790751f996a6d5fef5"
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
