class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.17.1.tgz"
  sha256 "b9e6cc1001bac4434fb4a59f3d0d055fd79913d7d4f310d9b2db1fcccff3d424"
  license "MIT"

  bottle do
    manifest_sha256 "a81f510a8f17c4e947818425383f8c687bc764c3abefcbd3884d0bc603e8f0fb"
    sha256 cellar: :any, arm64_golden_gate: "0c19c840e3024877e8dc190e88faa64c1afd10f84b0ddecaf30311e01410d27c"
    sha256 cellar: :any, arm64_tahoe:       "583e88a7ab9c19486fba4a808991941fde648c857eee64a1464a87f7eaff011d"
    sha256 cellar: :any, arm64_sequoia:     "737974202b4e4027377d3bde05d4880da7c42d2ebc2ab3bd99467f5a497c8bae"
    sha256 cellar: :any, arm64_linux:       "530b1ef68f582e9eb42740ac0aeda87929352bd9462a7b826c217f1701f0b389"
    sha256 cellar: :any, x86_64_linux:      "798408ca199528a2fe3841e963203751f731b7a4416d91424cd84761465b0bba"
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
