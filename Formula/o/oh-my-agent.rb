class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.22.2.tgz"
  sha256 "3dc6a7a3937b01df3630796e1251677fa71a73bd00dc052507df31dc03de1f6e"
  license "MIT"

  bottle do
    manifest_sha256 "66de522ee328b749184d8047c4c68c25f4eacc44f5e717b40c6a6017729e544b"
    sha256 cellar: :any, arm64_golden_gate: "15f59f994391b78a754287afdd9beb00f657bcd5ac2e3f723dcb61f85bb9f48d"
    sha256 cellar: :any, arm64_tahoe:       "4614370820ccdcfe0903efbd3ce02f17278d23c97430114f5f8898c7e27e58ab"
    sha256 cellar: :any, arm64_sequoia:     "97d93e14d1eb0e02c8ddd5fe282d8c16bf18dcc7f7145270c76be930184d902f"
    sha256 cellar: :any, arm64_linux:       "e4911761ecd86880a8cab2b42eab133f78043ea0e5601ff3bc356efae6a3c0a6"
    sha256 cellar: :any, x86_64_linux:      "3c8b22227304e34fc507a1882de3eaeefdd413dea27db095ab02a11b66c4eaf9"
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
