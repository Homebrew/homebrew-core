class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.7.1.tgz"
  sha256 "5e77f1a416eb575fb0b9069113499c3814a131d2ccd45962b67075cd1f8c5889"
  license "MIT"

  bottle do
    manifest_sha256 "a62a3c032536292617a0529b0e6aa7bda834eca51bcf44289c464caa3a394a05"
    sha256 cellar: :any, arm64_golden_gate: "ed1036e2bc9f54262997e730d6cb410df4c016f41c5a7eea08b93b1c93ca99ba"
    sha256 cellar: :any, arm64_tahoe:       "026d0c6e4dba7eb815cb91019a9f38846fc9a5bc6d3394a506da298ccdd7f9fe"
    sha256 cellar: :any, arm64_sequoia:     "c7c9cfddafa6cc3561325f6fb31c109e06a07e612e45ff7b4f9c7317d51140bc"
    sha256 cellar: :any, arm64_linux:       "4995b81808ed85c9d1525d229ba6091d6d83e76c41dd93222d0ed4a3daa79da7"
    sha256 cellar: :any, x86_64_linux:      "9f67f083dff3836accbaa180bc021fd288d61197e909d42a2bf3e428f28a7550"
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
