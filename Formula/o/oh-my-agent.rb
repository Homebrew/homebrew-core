class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.4.0.tgz"
  sha256 "a09e7a20df059ffb1c1baab3d3597a98350446aee7a3f195e6d4abf25557d099"
  license "MIT"

  bottle do
    manifest_sha256 "54e0102d13a4f709bd5c9c1af9d015fd8ad317bbe205d76ba6db5fdeb2f05dbd"
    sha256 cellar: :any, arm64_golden_gate: "ef1b080958d24f5b0471532b2130b0815df9509ebc01b6c65d30f1563ce07d4b"
    sha256 cellar: :any, arm64_tahoe:       "65151513f8bd84cf9a2f28838008dcac2c899185b7de212d94d8fa332ae92d0d"
    sha256 cellar: :any, arm64_sequoia:     "bf6741fe5fdd3218631f0690b74f1e6fe4eba4a3b7d183a404229666b37ab954"
    sha256 cellar: :any, arm64_linux:       "f472e6582bc6943b5de3e7418e3378bb88d7b2fe54b925c104e955c349d1c727"
    sha256 cellar: :any, x86_64_linux:      "97e68fbf9f2038d6d95043dda2e13542f0d8435cdf443c6a06fca4291a130dec"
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
