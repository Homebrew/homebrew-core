class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-28.0.16.tgz"
  sha256 "9235db28c87c93d93c747e623df17e34215d4e02abfb7e973bb690d8ad6b0f1e"
  license "MIT"

  bottle do
    manifest_sha256 "6848b37547692b1b30dd76967421cfaeb8815f393db6a04be3548a540412919a"
    sha256 cellar: :any, arm64_golden_gate: "54e518f6b31989f30d8f9ac3d413198d6284d785a26266532e7ffa10ff1a6c3a"
    sha256 cellar: :any, arm64_tahoe:       "5cfec1bbe2d309c40c17967a2e80fb7a4041a0c37067686665863bdb9bf75cd6"
    sha256 cellar: :any, arm64_sequoia:     "0f72d132809f8e9bab3ecd87e2ff3cb864415d6ec68e941f2e7ed6b53937e541"
    sha256 cellar: :any, arm64_linux:       "53d3e8f3c6dd040db533a43cc306428f53accbf802261ce588f27d0fd5d73604"
    sha256 cellar: :any, x86_64_linux:      "ebfc24248f9eca1fb8d0c3cc110f493f286432dc7c1eb474ee7e4680b610bbf0"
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
