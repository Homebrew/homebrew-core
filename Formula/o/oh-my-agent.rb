class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.4.3.tgz"
  sha256 "2e0e4af3e273c914d9d8136bac150ba79c93f38a14d24eec488c59cbbad9ff27"
  license "MIT"

  bottle do
    manifest_sha256 "11aea7617806160e6571658fc8c749069299d797a63ccf97275b89bbf8a6a3ae"
    sha256 cellar: :any, arm64_golden_gate: "a6398479a560579773d6d362e60d8c6dd2a97a21a36f398a7a39e8078b054a61"
    sha256 cellar: :any, arm64_tahoe:       "2ccee7c155b20c18a759ef2ef7303a75e77b6017e84c24decc597f3563b07068"
    sha256 cellar: :any, arm64_sequoia:     "05f6c9434cadd4f23cd5c0330a3ad5854e4651bc9150a34776ddf8f2e61e24e8"
    sha256 cellar: :any, arm64_linux:       "3b9612843607396805dbb155885d59c77f240a4d6adf099576981380d1379538"
    sha256 cellar: :any, x86_64_linux:      "5af08b348269edd051d9880a4f974a465a338c3488d36b467ac1d145c2f7b011"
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
