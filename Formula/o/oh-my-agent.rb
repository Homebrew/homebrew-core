class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.10.1.tgz"
  sha256 "36195c99f390756da304b18e781d56aa38fd3e4437ee1f1362bafb83d6cc0327"
  license "MIT"

  bottle do
    manifest_sha256 "dc4b0f74a18d0cc68008fa7cc45c9634c1539badf47e8db11f843d320012d1e8"
    sha256 cellar: :any, arm64_golden_gate: "20aa9436cfb748dc3254a5f075ce994f0a6e1bf39a2eba37a1bfe07159a3ff6e"
    sha256 cellar: :any, arm64_tahoe:       "1dfe88aef737ef4ee137df961b2fcdc8be8130358881f19828821bfb26fc8211"
    sha256 cellar: :any, arm64_sequoia:     "512e1dd8b3e0cccd1742e150da262818a8d89ab58a145aa91b4d47652af3023f"
    sha256 cellar: :any, arm64_linux:       "df56f14cf889b8f6e294cc2ed038496d0b12bb1cb3704db785e240a7ff1a44bf"
    sha256 cellar: :any, x86_64_linux:      "e634aa4cacf01bf8804d199c9872dbc54021ff2ae4b1e940d6088160ea18f975"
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
