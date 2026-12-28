class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.17.0.tgz"
  sha256 "4ad4fcea739d776774c0cb7da28364cc98665a809be5cb1192c47226fe79eda2"
  license "MIT"

  bottle do
    manifest_sha256 "36feebff0629507cba5388cfa1b92b32917f2b8f95536a581dd5fc53b2b00163"
    sha256 cellar: :any, arm64_golden_gate: "7b5361e6f95ac8c949ff53c5f52226953ed8f99f0758effedfadd05fad152c7b"
    sha256 cellar: :any, arm64_tahoe:       "f0198a6969846316eadf900bab1c8f3080bcf33a6080db435627fd06374e6d60"
    sha256 cellar: :any, arm64_sequoia:     "2311b1e82af2dd627e1211e8bf9d1c5814a1a329dd1fdf440e9752297dc1557c"
    sha256 cellar: :any, arm64_linux:       "01118ca1cc6909bbdbb63077d77fce7ae83ce4fcedf3763d5cee27d7c241a4bc"
    sha256 cellar: :any, x86_64_linux:      "f4a5c65f83e7f5d2b95b776244d2a69359733bb40421f5bb6b8a60bcaba8c654"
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
