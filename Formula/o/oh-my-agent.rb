class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.23.1.tgz"
  sha256 "29105c0937087673264a1dd98f21aae4c21dc1946088705fbf844781983c3a6a"
  license "MIT"

  bottle do
    manifest_sha256 "1bd07e9e8c683fce70c764d5a55fa60403b282e1f372e04a3a5b40052b8dd29d"
    sha256 cellar: :any, arm64_golden_gate: "896fb41515b2adf0dbb1d148fa0bbc6eebf6e0595b801a8497d2757fc686b25c"
    sha256 cellar: :any, arm64_tahoe:       "e5a48474801a09fd3a727f1faa1127ea2557f862642db102b4e4272db9b3ac32"
    sha256 cellar: :any, arm64_sequoia:     "0caddc79f3a5783a56fb67aca4759fbd986aacb5d742ec13af8c44ddec7ac203"
    sha256 cellar: :any, arm64_linux:       "fda40311791592119bd21d2eabe28cfb8c81d4210da59f37e36779ee49ee0704"
    sha256 cellar: :any, x86_64_linux:      "f61b5b935cd412d627b549f304f8612c135f13e6a2a203960300f8ee12c66c1d"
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
