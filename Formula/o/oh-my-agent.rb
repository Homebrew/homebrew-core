class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.10.0.tgz"
  sha256 "a35b115fcf25efa39a7f6af1f420aa6a0a6fafd0ab906d3a821197eb812b5688"
  license "MIT"

  bottle do
    manifest_sha256 "113238865e67701ac2e526b20ec4bcf5a3dfc90f621c4a078e2cfa2193163cc3"
    sha256 cellar: :any, arm64_golden_gate: "74f7d487f8b63bfd5a10e68b6d388ed4f6a6cb6d0ae2345984314c7557026c84"
    sha256 cellar: :any, arm64_tahoe:       "5be705081f8b7e307db4c34fc9f9c843803f32a718c4a76ac0819774d119c915"
    sha256 cellar: :any, arm64_sequoia:     "10266427b9f8fc3fce2ef4338c06316049af4a513d49b059260fd16a926035c2"
    sha256 cellar: :any, arm64_linux:       "4c1684056d92d4fe1b0f6860e4fda1159f2578afcbe5017de6ff101fb336ed0b"
    sha256 cellar: :any, x86_64_linux:      "417e8f2266e6933108bbc591e6f2068bb62fe05c926423a641422bc351d9d87c"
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
