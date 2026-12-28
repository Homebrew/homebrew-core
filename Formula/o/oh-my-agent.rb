class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.16.5.tgz"
  sha256 "15cd6a2cbee1672f7a3cdfbd209db39cebc644bc225f79dbfb0d8f2e8db914c1"
  license "MIT"

  bottle do
    manifest_sha256 "10f2dc00aabe17994eb30073cd143b5ec4119574f1cb96977a703f0ef54dd95f"
    sha256 cellar: :any, arm64_golden_gate: "4419e87dfa234658a56a857c70c0e437df58ee12689e3fbfc980c726a8377dde"
    sha256 cellar: :any, arm64_tahoe:       "726d94ae31668993a9c4e51b6ffb9f749b75630f8c50a29b72e7743bf2da9b5c"
    sha256 cellar: :any, arm64_sequoia:     "1a3b42a1f9c5ffc7069021626aa2e476aeacca76cc4b7002eced10a8ef37a59b"
    sha256 cellar: :any, arm64_linux:       "8613838869dd358e62c398e237bc0ffbd2e3263678bea7f8bce5044e1265b246"
    sha256 cellar: :any, x86_64_linux:      "aada6015d4ed4fc38f52b4d7503d949d58b71bd387f79acecfb71c4427f629e3"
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
